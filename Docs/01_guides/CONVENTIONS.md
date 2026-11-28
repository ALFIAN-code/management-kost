# Konvensi Pengembangan — Federated

> Aturan penulisan kode, naming, commit, dan pattern. AI dan developer wajib patuh. Detail stack ada di `Docs/00_overview/STACK.md`.

**Terakhir diupdate:** 2026-11-28

## Bahasa

- **Kode (TypeScript & Dart):** Bahasa Inggris untuk identifier (variable, function, class, file, endpoint).
- **Dokumen (`Docs/`, `PA/docs/`, `Project/docs/`):** Bahasa Indonesia.
- **Komentar kode:** Bahasa Inggris atau Indonesia ringkas untuk menjelaskan *why*, bukan *what*.

## Naming

| Elemen | Aturan | Contoh |
|---|---|---|
| Folder modul backend (NestJS) | `kebab-case` (sesuai ADR-015) | `auth/`, `building/`, `room/`, `lease/`, `ai-assistant/` |
| File backend (TypeScript) | `kebab-case.<role>.ts` | `room.module.ts`, `room.controller.ts`, `room.service.ts`, `room.entity.ts`, `create-room.dto.ts` |
| Class backend | `PascalCase` | `RoomService`, `RoomEntity`, `CreateRoomDto` |
| Function / method backend | `camelCase` | `findAvailableRooms()` |
| File Flutter (Dart) | `snake_case.dart` | `room_repository.dart`, `get_rooms_usecase.dart` |
| Class Flutter | `PascalCase` | `RoomEntity`, `GetRoomsUseCase`, `RoomBloc` |
| Tabel & kolom DB (PostgreSQL) | `snake_case`, tabel plural | `building_settings`, `refund_requests`, `building_id`, `created_at` |
| Endpoint REST API | Plural `kebab-case` | `/api/v1/room-types`, `/api/v1/refund-requests` |

## Format & Lint

- **Backend (`Project/backend/`):** ESLint + Prettier + Jest (`npm run lint`, `npm run test`, `npx tsc --noEmit`).
- **Frontend (`Project/frontend/`):** `dart format .` dan `flutter analyze` (wajib 0 issue sebelum commit), `flutter test`.
- **Docs:** Jangan biarkan placeholder `[...]` tersisa.

## Commit Message

Format Conventional Commits: `<tipe>(<scope?>): <deskripsi singkat>` — tipe: `feat`, `fix`, `docs`, `refactor`, `chore`, `build`, `test`.

Contoh:
- `feat(lease): tambah validasi anti-bentrok dengan pessimistic lock`
- `docs: ratifikasi ADR-015 dan revisi ERD 22 tabel`
- `fix(finance): pastikan verifikasi webhook Midtrans idempoten`

## Pattern Wajib

- **API Response Konsisten:** Semua respons backend wajib memakai wrapper `{ status, message, data, meta, errors }` sesuai `Docs/02_reference/API_STYLE.md`.
- **Isolasi Modul Backend:** Entity hanya didaftarkan di modul pemilik via `MikroOrmModule.forFeature([...])`. Komunikasi lintas modul wajib via `Module Gateway` (`QueryGateway` / `EventBus` / `ModuleRegistry`).
- **Tenant Scoping:** Seluruh query data gedung wajib melewati `TenantScopeGuard` dan menyaring berdasarkan `building_id`.
- **Flutter BLoC → UseCase → Repository:** BLoC dilarang depend ke `RepositoryImpl`, wajib melalui UseCase di layer `domain`.
- **Source-first untuk PA:** Klaim di `PA/latex/chapters/bab*.tex` wajib memiliki jejak bukti ke `Project/backend/src/modules/*`, `Project/frontend/lib/modules/*`, atau entri `PA/latex/refs/references.bib`.

## Pattern yang Dilarang

- **Dilarang** mengimpor entity atau mengakses tabel milik modul lain secara langsung di backend.
- **Dilarang** menyimpan FK fisik lintas modul di migration PostgreSQL.
- **Dilarang** memanggil API Midtrans atau WhatsApp Gateway langsung dari service domain (wajib via Adapter).
- **Dilarang** query/logic bisnis di dalam widget Flutter; **dilarang** membuat `lib/features/` atau `lib/src/` — gunakan `lib/modules/<nama>/`.
- **Dilarang** menduplikasi widget bersama — cek `lib/modules/shared/presentation/widgets/` terlebih dahulu dan gunakan parameter/variant.
- **Dilarang** hardcode secret/key atau base URL di kode — gunakan environment variables / `--dart-define`.

## Handling Error & Log

- **Backend:** Gunakan NestJS `Logger` dan `GlobalExceptionFilter`; dilarang meninggalkan `console.log()` debug.
- **Frontend:** Gunakan logger terstruktur / Dio interceptor; hindari `print()`.
- **Docs:** Setiap sesi kerja wajib menambahkan entry baru di paling atas `Docs/03_logs/PROGRESS_LOG.md` dan memperbarui `Docs/00_overview/STATE.md`.
