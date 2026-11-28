import { Migration } from '@mikro-orm/migrations';

export class Migration20261128000002_InitRoomLeaseAndPermissions extends Migration {
  override async up(): Promise<void> {
    // M3: Room Management (Core) — nol FK lintas modul
    this.addSql(`
      CREATE TABLE IF NOT EXISTS "room_types" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "building_id" uuid NOT NULL,
        "name" varchar(150) NOT NULL,
        "facilities" jsonb NOT NULL DEFAULT '[]'::jsonb,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);
    this.addSql(
      'CREATE INDEX IF NOT EXISTS "idx_room_types_building_id" ON "room_types" ("building_id");',
    );

    this.addSql(`
      CREATE TABLE IF NOT EXISTS "rooms" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "building_id" uuid NOT NULL,
        "room_type_id" uuid NOT NULL REFERENCES "room_types"("id") ON DELETE RESTRICT,
        "room_number" varchar(50) NOT NULL,
        "floor" integer NOT NULL DEFAULT 1,
        "capacity" integer NOT NULL DEFAULT 1,
        "physical_status" varchar(30) NOT NULL DEFAULT 'available',
        "base_price" numeric(14,2) NOT NULL,
        "description" text,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now(),
        CONSTRAINT "uq_rooms_building_number" UNIQUE ("building_id", "room_number")
      );
    `);
    this.addSql(
      'CREATE INDEX IF NOT EXISTS "idx_rooms_building_id" ON "rooms" ("building_id");',
    );

    this.addSql(`
      CREATE TABLE IF NOT EXISTS "room_images" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "room_id" uuid NOT NULL REFERENCES "rooms"("id") ON DELETE CASCADE,
        "image_url" varchar(500) NOT NULL,
        "is_primary" boolean NOT NULL DEFAULT false,
        "sort_order" integer NOT NULL DEFAULT 0,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);

    // M4: Occupancy & Schedule (Core) — nol FK lintas modul
    this.addSql(`
      CREATE TABLE IF NOT EXISTS "occupancies" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "building_id" uuid NOT NULL,
        "room_id" uuid NOT NULL,
        "primary_user_id" uuid NOT NULL,
        "start_date" date NOT NULL,
        "end_date" date NOT NULL,
        "status" varchar(30) NOT NULL,
        "agreed_price" numeric(14,2) NOT NULL,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);
    this.addSql(
      'CREATE INDEX IF NOT EXISTS "idx_occupancies_building_id" ON "occupancies" ("building_id");',
    );
    this.addSql(
      'CREATE INDEX IF NOT EXISTS "idx_occupancies_room_id" ON "occupancies" ("room_id");',
    );
    this.addSql(
      'CREATE INDEX IF NOT EXISTS "idx_occupancies_primary_user_id" ON "occupancies" ("primary_user_id");',
    );
    this.addSql(
      'CREATE INDEX IF NOT EXISTS "idx_occupancies_status" ON "occupancies" ("status");',
    );

    this.addSql(`
      CREATE TABLE IF NOT EXISTS "occupancy_members" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "occupancy_id" uuid NOT NULL REFERENCES "occupancies"("id") ON DELETE CASCADE,
        "user_id" uuid NOT NULL,
        "slot_number" integer NOT NULL DEFAULT 1,
        "check_in_at" timestamptz,
        "check_out_at" timestamptz,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);
    this.addSql(
      'CREATE INDEX IF NOT EXISTS "idx_occupancy_members_user_id" ON "occupancy_members" ("user_id");',
    );

    // Seed permissions granular (F02 Dynamic RBAC)
    this.addSql(`
      INSERT INTO "permissions" ("name", "module", "description") VALUES
        ('building:read', 'building', 'Melihat informasi dan pengaturan gedung'),
        ('building:write', 'building', 'Membuat, mengubah, atau menghapus gedung'),
        ('building:settings', 'building', 'Mengubah kebijakan sewa dan saklar modul gedung'),
        ('rbac:read', 'auth', 'Melihat daftar role dan permission'),
        ('rbac:write', 'auth', 'Membuat, mengubah, atau menghapus role kustom dan penugasan'),
        ('staff:manage', 'auth', 'Mengelola akun staf dan daftar pengguna'),
        ('room:read', 'room', 'Melihat tipe kamar dan unit kamar'),
        ('room:write', 'room', 'Membuat dan mengubah tipe kamar, unit kamar, dan foto'),
        ('room:delete', 'room', 'Menghapus tipe kamar, unit kamar, dan foto'),
        ('occupancy:read', 'lease', 'Melihat kontrak hunian dan dasbor okupansi'),
        ('occupancy:assign', 'lease', 'Menempatkan penghuni dan menambah anggota kamar'),
        ('occupancy:approve', 'lease', 'Menyetujui atau menolak pengajuan sewa'),
        ('occupancy:checkin', 'lease', 'Mencatat check-in penghuni'),
        ('occupancy:checkout', 'lease', 'Mencatat check-out penghuni'),
        ('occupancy:cancel', 'lease', 'Membatalkan kontrak sewa sebelum check-in'),
        ('finance:view_invoice', 'finance', 'Melihat tagihan sewa'),
        ('finance:manage_payment', 'finance', 'Memverifikasi pembayaran manual'),
        ('finance:manage_refund', 'finance', 'Memproses permohonan refund'),
        ('finance:record_expense', 'finance', 'Mencatat pengeluaran operasional'),
        ('finance:report', 'finance', 'Melihat ringkasan laporan keuangan'),
        ('maintenance:view_ticket', 'maintenance', 'Melihat tiket kerusakan fasilitas'),
        ('maintenance:update_ticket', 'maintenance', 'Memproses dan memperbarui tiket kerusakan'),
        ('maintenance:manage_schedule', 'maintenance', 'Mengelola jadwal perawatan berkala'),
        ('inventory:read', 'inventory', 'Melihat inventaris aset'),
        ('inventory:write', 'inventory', 'Mengelola inventaris dan audit aset'),
        ('guest:log_entry', 'guest', 'Mencatat tamu masuk'),
        ('guest:checkout', 'guest', 'Mencatat tamu keluar'),
        ('notification:send', 'notification', 'Mengirim pengingat notifikasi manual'),
        ('ai:query', 'ai-assistant', 'Menggunakan asisten analitik AI (read-only)')
      ON CONFLICT ("name") DO NOTHING;
    `);

    // Seed izin bawaan untuk admin & resident
    this.addSql(`
      INSERT INTO "role_permissions" ("role_id", "permission_id")
      SELECT r.id, p.id
      FROM "roles" r
      JOIN "permissions" p ON p.name IN (
        'building:read', 'building:settings', 'rbac:read', 'staff:manage',
        'room:read', 'room:write', 'room:delete',
        'occupancy:read', 'occupancy:assign', 'occupancy:approve',
        'occupancy:checkin', 'occupancy:checkout', 'occupancy:cancel',
        'finance:view_invoice', 'finance:manage_payment', 'finance:manage_refund',
        'finance:record_expense', 'finance:report',
        'maintenance:view_ticket', 'maintenance:update_ticket', 'maintenance:manage_schedule',
        'inventory:read', 'inventory:write',
        'guest:log_entry', 'guest:checkout',
        'notification:send', 'ai:query'
      )
      WHERE r.name = 'admin'
      ON CONFLICT DO NOTHING;
    `);

    this.addSql(`
      INSERT INTO "role_permissions" ("role_id", "permission_id")
      SELECT r.id, p.id
      FROM "roles" r
      JOIN "permissions" p ON p.name IN ('room:read', 'occupancy:read')
      WHERE r.name = 'resident'
      ON CONFLICT DO NOTHING;
    `);
  }

  override async down(): Promise<void> {
    this.addSql('DROP TABLE IF EXISTS "occupancy_members";');
    this.addSql('DROP TABLE IF EXISTS "occupancies";');
    this.addSql('DROP TABLE IF EXISTS "room_images";');
    this.addSql('DROP TABLE IF EXISTS "rooms";');
    this.addSql('DROP TABLE IF EXISTS "room_types";');
  }
}
