import { LockMode } from '@mikro-orm/core';
import { EntityManager, FilterQuery } from '@mikro-orm/postgresql';
import {
  BadRequestException,
  ForbiddenException,
  Inject,
  Injectable,
  NotFoundException,
  UnprocessableEntityException,
} from '@nestjs/common';
import { EventEmitter2, OnEvent } from '@nestjs/event-emitter';
import { DOMAIN_EVENTS } from '../../gateway/events/domain-events';
import {
  AUTH_QUERY_PORT,
  BUILDING_QUERY_PORT,
  ROOM_QUERY_PORT,
  type AuthQueryPort,
  type AuthenticatedUser,
  type BuildingQueryPort,
  type RoomQueryPort,
} from '../../gateway/ports/query-gateway.port';
import { AddOccupancyMemberDto } from './dto/add-occupancy-member.dto';
import { CreateOccupancyDto } from './dto/create-occupancy.dto';
import { ListOccupanciesQueryDto } from './dto/list-occupancies-query.dto';
import { OccupancyMemberEntity } from './entities/occupancy-member.entity';
import { OccupancyEntity, OccupancyStatus } from './entities/occupancy.entity';

const ACTIVE_OCCUPANCY_STATUSES = [
  OccupancyStatus.PENDING_APPROVAL,
  OccupancyStatus.PENDING_PAYMENT,
  OccupancyStatus.RESERVED,
  OccupancyStatus.ACTIVE,
];

function addMonthsIsoDate(startDateIso: string, months: number): string {
  const [y, m, d] = startDateIso.slice(0, 10).split('-').map(Number);
  const dt = new Date(Date.UTC(y, m - 1 + months, d));
  return dt.toISOString().slice(0, 10);
}

@Injectable()
export class LeaseService {
  constructor(
    private readonly em: EntityManager,
    private readonly eventEmitter: EventEmitter2,
    @Inject(AUTH_QUERY_PORT)
    private readonly authQueryPort: AuthQueryPort,
    @Inject(BUILDING_QUERY_PORT)
    private readonly buildingQueryPort: BuildingQueryPort,
    @Inject(ROOM_QUERY_PORT)
    private readonly roomQueryPort: RoomQueryPort,
  ) {}

  async createOccupancy(
    headerBuildingId: string | undefined,
    dto: CreateOccupancyDto,
    actor: AuthenticatedUser,
  ) {
    const buildingId = headerBuildingId ?? dto.buildingId;
    if (!buildingId) {
      throw new BadRequestException(
        'buildingId atau header X-Building-ID wajib diisi',
      );
    }

    const policy = await this.buildingQueryPort.getBuildingPolicy(buildingId);
    if (!policy) {
      throw new NotFoundException('Gedung atau pengaturannya tidak ditemukan');
    }

    const room = await this.roomQueryPort.findRoomForLease(
      buildingId,
      dto.roomId,
    );
    if (!room) {
      throw new NotFoundException('Kamar tidak ditemukan pada gedung ini');
    }

    if (room.physicalStatus !== 'available') {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: {
          roomId: ['Kamar sedang dalam perawatan (under_maintenance)'],
        },
      });
    }

    const permissions = actor.isOwner
      ? ['*']
      : await this.authQueryPort.getUserPermissions(actor.id, buildingId);
    const canAssign = actor.isOwner || permissions.includes('occupancy:assign');

    if (dto.primaryUserId && dto.primaryUserId !== actor.id) {
      if (!canAssign) {
        throw new ForbiddenException(
          'Anda tidak memiliki izin menempatkan penghuni lain',
        );
      }
      const hasAccess = await this.authQueryPort.hasBuildingAccess(
        actor.id,
        buildingId,
      );
      if (!hasAccess) {
        throw new ForbiddenException('Anda tidak memiliki akses ke gedung ini');
      }
    }

    if (policy.bookingPolicy === 'ADMIN_ASSIGN_ONLY' && !canAssign) {
      throw new ForbiddenException(
        'Gedung ini hanya mengizinkan penempatan kamar oleh pengelola',
      );
    }

    if (dto.durationMonths < policy.minRentalMonths) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: {
          durationMonths: [
            `Durasi sewa minimal untuk gedung ini adalah ${policy.minRentalMonths} bulan`,
          ],
        },
      });
    }

    const startDate = dto.startDate.slice(0, 10);
    const endDate = addMonthsIsoDate(startDate, dto.durationMonths);
    const primaryUserId = dto.primaryUserId ?? actor.id;
    const agreedPrice =
      canAssign && dto.agreedPrice ? dto.agreedPrice : room.basePrice;

    const initialStatus =
      policy.bookingPolicy === 'SELF_SERVICE_APPROVAL' && !canAssign
        ? OccupancyStatus.PENDING_APPROVAL
        : policy.isFinanceActive && policy.bookingFeeMode !== 'NO_DP'
          ? OccupancyStatus.PENDING_PAYMENT
          : OccupancyStatus.RESERVED;

    const created = await this.em.transactional(async (tx) => {
      await tx.execute('SELECT pg_advisory_xact_lock(hashtext(?))', [
        dto.roomId,
      ]);

      const overlapping = await tx.find(
        OccupancyEntity,
        {
          buildingId,
          roomId: dto.roomId,
          status: { $in: ACTIVE_OCCUPANCY_STATUSES },
          startDate: { $lt: endDate },
          endDate: { $gt: startDate },
        },
        { lockMode: LockMode.PESSIMISTIC_WRITE },
      );

      if (overlapping.length >= room.capacity) {
        throw new UnprocessableEntityException({
          message: 'Validasi gagal',
          errors: {
            startDate: [
              'Kamar sudah terpesan atau kapasitas penuh pada periode tersebut',
            ],
          },
        });
      }

      const occupancy = tx.create(OccupancyEntity, {
        buildingId,
        roomId: dto.roomId,
        primaryUserId,
        startDate,
        endDate,
        status: initialStatus,
        agreedPrice,
      });

      const member = tx.create(OccupancyMemberEntity, {
        occupancy,
        userId: primaryUserId,
        slotNumber: overlapping.length + 1,
      });

      await tx.persist([occupancy, member]).flush();
      return occupancy;
    });

    this.eventEmitter.emit(DOMAIN_EVENTS.OCCUPANCY_CREATED, {
      occupancyId: created.id,
      buildingId: created.buildingId,
      roomId: created.roomId,
      primaryUserId: created.primaryUserId,
      status: created.status,
      agreedPrice: created.agreedPrice,
      startDate: created.startDate,
      endDate: created.endDate,
    });

    return created;
  }

  async approveOccupancy(buildingId: string, id: string) {
    const occupancy = await this.findOccupancyOrFail(buildingId, id);
    if (occupancy.status !== OccupancyStatus.PENDING_APPROVAL) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: {
          status: [
            `Persetujuan hanya berlaku dari status pending_approval (saat ini: ${occupancy.status})`,
          ],
        },
      });
    }

    const policy = await this.buildingQueryPort.getBuildingPolicy(buildingId);
    const needsPayment =
      Boolean(policy?.isFinanceActive) && policy?.bookingFeeMode !== 'NO_DP';

    occupancy.status = needsPayment
      ? OccupancyStatus.PENDING_PAYMENT
      : OccupancyStatus.RESERVED;
    await this.em.flush();

    this.eventEmitter.emit(DOMAIN_EVENTS.OCCUPANCY_APPROVED, {
      occupancyId: occupancy.id,
      buildingId: occupancy.buildingId,
      primaryUserId: occupancy.primaryUserId,
      status: occupancy.status,
    });

    return occupancy;
  }

  async rejectOccupancy(buildingId: string, id: string) {
    const occupancy = await this.findOccupancyOrFail(buildingId, id);
    if (occupancy.status !== OccupancyStatus.PENDING_APPROVAL) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: {
          status: [
            `Penolakan hanya berlaku dari status pending_approval (saat ini: ${occupancy.status})`,
          ],
        },
      });
    }

    occupancy.status = OccupancyStatus.REJECTED;
    await this.em.flush();
    return occupancy;
  }

  async markPaid(buildingId: string, id: string) {
    const occupancy = await this.findOccupancyOrFail(buildingId, id);
    if (occupancy.status !== OccupancyStatus.PENDING_PAYMENT) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: {
          status: [
            `Transisi lunas awal hanya berlaku dari pending_payment (saat ini: ${occupancy.status})`,
          ],
        },
      });
    }

    occupancy.status = OccupancyStatus.RESERVED;
    await this.em.flush();
    return occupancy;
  }

  @OnEvent(DOMAIN_EVENTS.INVOICE_PAID)
  async handleInvoicePaid(payload: {
    buildingId: string;
    occupancyId: string;
  }): Promise<void> {
    const occupancy = await this.em.findOne(OccupancyEntity, {
      id: payload.occupancyId,
      buildingId: payload.buildingId,
    });
    if (occupancy && occupancy.status === OccupancyStatus.PENDING_PAYMENT) {
      occupancy.status = OccupancyStatus.RESERVED;
      await this.em.flush();
    }
  }

  async checkIn(buildingId: string, id: string) {
    const occupancy = await this.findOccupancyOrFail(buildingId, id);
    if (occupancy.status !== OccupancyStatus.RESERVED) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: {
          status: [
            `Check-in hanya dapat dilakukan dari status reserved (saat ini: ${occupancy.status})`,
          ],
        },
      });
    }

    const now = new Date();
    occupancy.status = OccupancyStatus.ACTIVE;

    const primaryMember = await this.em.findOne(OccupancyMemberEntity, {
      occupancy,
      userId: occupancy.primaryUserId,
    });
    if (primaryMember && !primaryMember.checkInAt) {
      primaryMember.checkInAt = now;
    }

    await this.em.flush();
    return occupancy;
  }

  async checkOut(buildingId: string, id: string) {
    const occupancy = await this.findOccupancyOrFail(buildingId, id);
    if (occupancy.status !== OccupancyStatus.ACTIVE) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: {
          status: [
            `Check-out hanya dapat dilakukan dari status active (saat ini: ${occupancy.status})`,
          ],
        },
      });
    }

    const now = new Date();
    occupancy.status = OccupancyStatus.COMPLETED;

    const members = await this.em.find(OccupancyMemberEntity, { occupancy });
    for (const m of members) {
      if (!m.checkOutAt) {
        m.checkOutAt = now;
      }
    }

    await this.em.flush();
    return occupancy;
  }

  async cancel(
    buildingId: string,
    id: string,
    actor: AuthenticatedUser,
  ) {
    const occupancy = await this.findOccupancyOrFail(buildingId, id);

    if (occupancy.primaryUserId !== actor.id && !actor.isOwner) {
      const perms = await this.authQueryPort.getUserPermissions(
        actor.id,
        buildingId,
      );
      if (!perms.includes('occupancy:cancel')) {
        throw new ForbiddenException(
          'Anda tidak memiliki izin membatalkan kontrak sewa ini',
        );
      }
    }

    const cancellable = [
      OccupancyStatus.PENDING_APPROVAL,
      OccupancyStatus.PENDING_PAYMENT,
      OccupancyStatus.RESERVED,
    ];
    if (!cancellable.includes(occupancy.status)) {
      throw new UnprocessableEntityException({
        message: 'Validasi gagal',
        errors: {
          status: [
            occupancy.status === OccupancyStatus.ACTIVE
              ? 'Sewa sudah active (check-in); gunakan check-out tanpa refund'
              : `Kontrak berstatus ${occupancy.status} tidak dapat dibatalkan`,
          ],
        },
      });
    }

    occupancy.status = OccupancyStatus.CANCELLED;
    await this.em.flush();

    this.eventEmitter.emit(DOMAIN_EVENTS.OCCUPANCY_CANCELLED, {
      occupancyId: occupancy.id,
      buildingId: occupancy.buildingId,
      roomId: occupancy.roomId,
      primaryUserId: occupancy.primaryUserId,
    });

    return occupancy;
  }

  async addMember(
    buildingId: string,
    occupancyId: string,
    dto: AddOccupancyMemberDto,
  ) {
    const occupancy = await this.findOccupancyOrFail(buildingId, occupancyId);
    const existingCount = await this.em.count(OccupancyMemberEntity, {
      occupancy,
    });
    const member = this.em.create(OccupancyMemberEntity, {
      occupancy,
      userId: dto.userId,
      slotNumber: dto.slotNumber ?? existingCount + 1,
    });
    await this.em.persist(member).flush();
    return member;
  }

  async listOccupancies(
    buildingId: string,
    query: ListOccupanciesQueryDto,
    actor: AuthenticatedUser,
  ) {
    const where: FilterQuery<OccupancyEntity> = { buildingId };
    if (query.status !== undefined) where.status = query.status;
    if (query.roomId !== undefined) where.roomId = query.roomId;

    const perms = actor.isOwner
      ? ['*']
      : await this.authQueryPort.getUserPermissions(actor.id, buildingId);
    const isStaff =
      actor.isOwner ||
      perms.includes('occupancy:assign') ||
      perms.includes('occupancy:approve');
    if (!isStaff) {
      where.primaryUserId = actor.id;
    }

    const offset = (query.page - 1) * query.limit;
    const [items, total] = await this.em.findAndCount(OccupancyEntity, where, {
      populate: ['members'],
      limit: query.limit,
      offset,
      orderBy: { createdAt: 'DESC' },
    });

    const enriched = await this.enrichOccupancies(items);

    return {
      items: enriched,
      meta: {
        page: query.page,
        limit: query.limit,
        total,
        totalPages: Math.max(1, Math.ceil(total / query.limit)),
      },
    };
  }

  async listMyOccupancies(actor: AuthenticatedUser) {
    const items = await this.em.find(
      OccupancyEntity,
      { primaryUserId: actor.id },
      { populate: ['members'], orderBy: { createdAt: 'DESC' } },
    );
    return this.enrichOccupancies(items);
  }

  private async enrichOccupancies(items: OccupancyEntity[]) {
    if (items.length === 0) {
      return [];
    }

    const buildingIds = [...new Set(items.map((o) => o.buildingId))];
    const [roomsByBuilding, userMap] = await Promise.all([
      Promise.all(
        buildingIds.map(async (bId) => ({
          bId,
          rooms: await this.roomQueryPort.listRoomsSummaryByBuilding(bId),
        })),
      ),
      this.authQueryPort.getUsersSummaryByIds(
        items.map((o) => o.primaryUserId),
      ),
    ]);

    const roomMap = new Map<string, { roomNumber: string; roomTypeName: string }>();
    for (const group of roomsByBuilding) {
      for (const room of group.rooms) {
        roomMap.set(room.id, {
          roomNumber: room.roomNumber,
          roomTypeName: room.roomTypeName,
        });
      }
    }

    return items.map((occ) => {
      const roomInfo = roomMap.get(occ.roomId);
      const userInfo = userMap[occ.primaryUserId];
      return {
        id: occ.id,
        buildingId: occ.buildingId,
        roomId: occ.roomId,
        primaryUserId: occ.primaryUserId,
        startDate: occ.startDate,
        endDate: occ.endDate,
        status: occ.status,
        agreedPrice: occ.agreedPrice,
        members: occ.members,
        roomNumber: roomInfo?.roomNumber ?? null,
        roomTypeName: roomInfo?.roomTypeName ?? null,
        residentName: userInfo?.name ?? null,
        residentEmail: userInfo?.email ?? null,
      };
    });
  }

  async getOccupancyById(
    buildingId: string,
    id: string,
    actor: AuthenticatedUser,
  ) {
    const occupancy = await this.em.findOne(
      OccupancyEntity,
      { id, buildingId },
      { populate: ['members'] },
    );
    if (!occupancy) {
      throw new NotFoundException('Kontrak hunian tidak ditemukan');
    }

    if (occupancy.primaryUserId !== actor.id && !actor.isOwner) {
      const perms = await this.authQueryPort.getUserPermissions(
        actor.id,
        buildingId,
      );
      if (!perms.includes('occupancy:assign')) {
        throw new ForbiddenException(
          'Anda tidak memiliki akses melihat detail kontrak ini',
        );
      }
    }

    return occupancy;
  }

  async getOccupancyDashboard(buildingId: string) {
    const rooms =
      await this.roomQueryPort.listRoomsSummaryByBuilding(buildingId);

    const activeOrPending = await this.em.find(OccupancyEntity, {
      buildingId,
      status: {
        $in: [
          OccupancyStatus.ACTIVE,
          OccupancyStatus.RESERVED,
          OccupancyStatus.PENDING_PAYMENT,
          OccupancyStatus.PENDING_APPROVAL,
        ],
      },
    });

    const userMap = await this.authQueryPort.getUsersSummaryByIds(
      activeOrPending.map((o) => o.primaryUserId),
    );

    const occupanciesByRoom = new Map<string, OccupancyEntity[]>();
    for (const occ of activeOrPending) {
      const list = occupanciesByRoom.get(occ.roomId) ?? [];
      list.push(occ);
      occupanciesByRoom.set(occ.roomId, list);
    }

    let occupiedRooms = 0;
    let reservedRooms = 0;
    let availableRooms = 0;
    let underMaintenanceRooms = 0;

    const units = rooms.map((room) => {
      const roomOccupancies = occupanciesByRoom.get(room.id) ?? [];
      const activeCount = roomOccupancies.filter(
        (o) => o.status === OccupancyStatus.ACTIVE,
      ).length;
      const reservedCount = roomOccupancies.filter(
        (o) => o.status !== OccupancyStatus.ACTIVE,
      ).length;

      let occupancyState: string;
      if (room.physicalStatus === 'under_maintenance') {
        occupancyState = 'under_maintenance';
        underMaintenanceRooms += 1;
      } else if (activeCount > 0) {
        occupancyState = 'occupied';
        occupiedRooms += 1;
      } else if (reservedCount > 0) {
        occupancyState = 'reserved';
        reservedRooms += 1;
      } else {
        occupancyState = 'available';
        availableRooms += 1;
      }

      return {
        ...room,
        occupancyState,
        activeSlots: activeCount,
        occupants: roomOccupancies.map((o) => ({
          occupancyId: o.id,
          status: o.status,
          startDate: o.startDate,
          endDate: o.endDate,
          resident: userMap[o.primaryUserId] ?? null,
        })),
      };
    });

    const totalRooms = rooms.length;
    const occupancyRate =
      totalRooms > 0 ? Math.round((occupiedRooms / totalRooms) * 1000) / 10 : 0;

    return {
      summary: {
        totalRooms,
        occupiedRooms,
        reservedRooms,
        availableRooms,
        underMaintenanceRooms,
        occupancyRate,
      },
      units,
    };
  }

  private async findOccupancyOrFail(
    buildingId: string,
    id: string,
  ): Promise<OccupancyEntity> {
    const occupancy = await this.em.findOne(OccupancyEntity, {
      id,
      buildingId,
    });
    if (!occupancy) {
      throw new NotFoundException('Kontrak hunian tidak ditemukan');
    }
    return occupancy;
  }
}
