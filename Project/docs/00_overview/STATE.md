# Project State — Kode

**Terakhir diupdate:** 2026-11-28
**Fase:** Sprint 0 (Fondasi) selesai (Bagian A, B, & C); siap verifikasi live Docker (setelah OrbStack/Docker aktif) dan masuk **Sprint 1 (4 Modul Core + Dashboard)**.

## Status Komponen

| Komponen | Path | Status | Catatan |
|---|---|---|---|
| Infra | `Project/infra/` | ✅ Scaffold selesai | `docker-compose.yml` (PostgreSQL 16 + Keycloak 26 + profile `full` BE/FE), `init-databases.sql`, `realm-export.json` (`kost-management`), `.env.example`; `docker compose config` valid |
| Backend | `Project/backend/` | ✅ Scaffold selesai | NestJS 11 + MikroORM 6 + PostgreSQL, `GatewayModule` (`JwtAuthGuard` JWKS, `TenantScopeGuard`, `ModuleToggleGuard`, `PermissionGuard`, `ModuleRegistryService`), `ResponseEnvelopeInterceptor`, `GlobalExceptionFilter`, `Migration20261128000001_InitAuthAndBuilding`, 10 modul (`auth`, `building` + 8 skeleton), `/api/v1/health`, `/api/v1/auth/me`, Swagger `/api/docs`; build, lint, & 5/5 test suite (11/11 test) lulus |
| Frontend | `Project/frontend/` | ✅ Scaffold selesai | Flutter Web `3.41.2` Clean Architecture, `OidcService` (PKCE Keycloak), `DioClient` (`Authorization` + `X-Building-ID`), `AppRouter` (AutoRoute), `AuthBloc`, `LoginPage`, `OidcCallbackPage`, `DashboardHomePage`, `AppShellScaffold`; `flutter analyze` 0 issue & `flutter test` lulus |
| Legacy | `_legacy/` | 📦 Arsip (gitignored) | Kode Laravel + Flutter lama sebagai referensi lokal |

## Next

1. Nyalakan Docker daemon (OrbStack) lalu jalankan `docker compose up -d postgres keycloak` di `Project/infra/`, `npx mikro-orm migration:up` + `npm run start:dev` di `Project/backend/`, dan `flutter run -d chrome --web-port 8081` di `Project/frontend/` untuk verifikasi login end-to-end.
2. Masuk **Sprint 1**: implementasi penuh 4 modul Core (`auth` Dynamic RBAC, `building` CRUD + settings, `room` tipe/kamar/foto, `lease` booking anti-bentrok + state machine + Occupancy Dashboard).
