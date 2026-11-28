# Stack Aktif — Federated Fullstack

> Stack resmi hasil ratifikasi **ADR-011**, **ADR-012**, **ADR-014**, **ADR-015**, dan **ADR-016**.

**Stack:** `fullstack` — Backend NestJS Modular Monolith + Frontend Flutter Web
**Tipe:** `fullstack`
**Versi:** Node.js 26.x (min 20+), NestJS 10/11 (TypeScript), MikroORM 6 (PostgreSQL 16), Flutter 3.41.x, Dart 3.11.x

**Alasan pilih stack ini:** Sistem manajemen kost multi-gedung membutuhkan batas modul yang ditegakkan di tingkat kompilasi dan DI (`@Module()` NestJS + `MikroOrmModule.forFeature`), dukungan tipe finansial presisi (`NUMERIC`) dan event payload (`JSONB`) di PostgreSQL, serta autentikasi OIDC terpusat lewat Keycloak. Flutter Web dipilih sebagai platform antarmuka utama web-first dengan kesiapan ekspansi mobile dalam satu codebase.

---

## Aturan Stack Terpilih

### 1. Backend — NestJS Modular Monolith (`Project/backend/`)

**Struktur Folder Wajib:**
```text
Project/backend/
├── src/
│   ├── common/                  # Envelope interceptor, global exception filter, DTO, decorators
│   ├── gateway/                 # Module Gateway: QueryGateway, EventBus, ModuleRegistry, TenantScopeGuard
│   ├── adapters/
│   │   ├── payment/             # PaymentGatewayPort + MidtransAdapter
│   │   └── notification/        # NotificationChannelPort + WhatsAppAdapter + EmailAdapter
│   └── modules/                 # 10 Modul Terenkapsulasi (BAB 3 & ADR-015)
│       ├── auth/                # M1: User & Access Control (Dynamic RBAC)
│       ├── building/            # M2: Property & Building + building_settings
│       ├── room/                # M3: Room Management (room_types, rooms, room_images)
│       ├── lease/               # M4: Occupancy & Schedule (occupancies, occupancy_members)
│       ├── finance/             # O1: invoices, payments, fines, expenses, refund_requests
│       ├── maintenance/         # O2: damage_reports, damage_report_logs, maintenance_schedules
│       ├── inventory/           # O3: inventories, room_inventories
│       ├── guest/               # O4: guests
│       ├── notification/        # O5: notification_logs
│       └── ai-assistant/        # O6: MCP Server JSON-RPC 2.0 (stateless read-only via QueryGateway)
├── migrations/                  # MikroORM migrations (PostgreSQL)
└── test/                        # Unit & e2e tests (Jest + Supertest)
```

**Anatomi & Aturan Modul:**
1. Controller → Service → MikroORM Repository/EntityManager (hanya entity milik modul sendiri).
2. Daftarkan entity per modul via `MikroOrmModule.forFeature([...])`. **Dilarang** mengimpor entity atau tabel modul lain secara langsung.
3. Mutasi lintas modul dilakukan secara asinkron lewat `EventBus` (`@nestjs/event-emitter`); pembacaan lintas modul lewat `QueryGateway` (interface/port terdeklarasi).
4. Anti-bentrok booking pada `lease` wajib menggunakan `LockMode.PESSIMISTIC_WRITE` (`SELECT ... FOR UPDATE`) di dalam transaksi MikroORM.

**Library Utama Backend:**
| Library | Fungsi |
|---|---|
| `@nestjs/core`, `@nestjs/common` | Framework backend modular |
| `@mikro-orm/nestjs`, `@mikro-orm/postgresql` | ORM PostgreSQL, entity isolation per modul, migrations |
| `@nestjs/event-emitter`, `@nestjs/schedule` | Event Bus internal & cron job (invoice H-7, pelunasan H-3, expiry DP) |
| `class-validator`, `class-transformer` | Validasi DTO terstandar (HTTP 422) |
| `@nestjs/swagger` | Dokumentasi OpenAPI interaktif (`/api/docs`) |
| `jose` / `jwks-rsa` + `@nestjs/passport` | Verifikasi stateless JWT Keycloak via JWKS |
| `midtrans-client` | Integrasi SNAP & webhook SHA-512 (diisolasi dalam `MidtransAdapter`) |
| `@modelcontextprotocol/sdk` | Adapter server MCP JSON-RPC 2.0 read-only |

### 2. Frontend — Flutter Web Clean Architecture (`Project/frontend/`)

**Struktur Folder Wajib:**
```text
Project/frontend/lib/
├── core/                        # Config/env, DI (GetIt), routing (AutoRoute), Dio + auth interceptor, theme/tokens, error/failure
└── modules/
    ├── shared/                  # Komponen UI bersama (presentation/widgets/)
    └── <nama_modul>/            # auth, building, room, lease, finance, maintenance, inventory, guest, notification, ai_assistant
        ├── data/                # datasource, model/DTO (toEntity), repository_impl
        ├── domain/              # entity, abstract repository, usecase
        └── presentation/        # bloc/cubit, pages, widgets
```

**Aturan Wajib Flutter:**
- **Dependency Rule:** `presentation → domain ← data`. Domain dilarang mengimpor Flutter/Material/Dio. BLoC wajib bergantung pada UseCase, bukan `RepositoryImpl`.
- Sebelum membuat widget baru, cek `lib/modules/shared/presentation/widgets/` terlebih dahulu (reuse via parameter/variant).
- Jangan hardcode warna, ukuran font, atau base URL — gunakan design token dan `env.dart` / `--dart-define`.
- 1 widget/function maksimal ~50 baris; `flutter analyze` wajib 0 issue sebelum commit.

**Library Utama Frontend:**
`flutter_bloc`, `get_it`, `auto_route`, `dio`, `equatable`, `flutter_secure_storage` (atau web token storage aman untuk sesi OIDC PKCE).

### 3. Infrastruktur & AuthN (`Project/infra/`)

- **PostgreSQL 16** (shared DB dengan `building_id` row-level scoping, nol FK fisik lintas modul).
- **Keycloak OIDC** hanya untuk autentikasi (login, registrasi penghuni, verifikasi email, lupa kata sandi); otorisasi RBAC dinamis sepenuhnya berada di PostgreSQL.
- **Docker Compose** di `Project/infra/docker-compose.yml` mengorkestrasi `postgres`, `keycloak` (+ realm export), `backend`, dan `frontend`.

---

## Command Penting

| Scope | Perlu | Command |
|---|---|---|
| Infra | Jalankan DB & Keycloak | `cd Project/infra && docker compose up -d` |
| Backend | Install & dev server | `cd Project/backend && npm install && npm run start:dev` |
| Backend | Migration PostgreSQL | `npx mikro-orm migration:up` |
| Backend | Lint & test | `npm run lint && npm run test` |
| Backend | API Docs (Swagger) | `GET http://localhost:3000/api/docs` |
| Frontend | Install & jalankan Web | `cd Project/frontend && flutter pub get && flutter run -d chrome` |
| Frontend | Build codegen (jika pakai) | `dart run build_runner build --delete-conflicting-outputs` |
| Frontend | Analyze & format | `dart format . && flutter analyze` |
| Frontend | Test | `flutter test` |
