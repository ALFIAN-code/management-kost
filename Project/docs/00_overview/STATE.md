# Project State — Kode

**Terakhir diupdate:** 2026-11-28
**Fase:** **Sprint 1 (A & B) selesai** — Backend & Frontend Flutter Web 4 Modul Core siap diuji coba live *end-to-end*, sebelum lanjut ke **Sprint 2 (`finance` + Midtrans)**.

## Status Komponen

| Komponen | Path | Status | Catatan |
|---|---|---|---|
| Infra | `Project/infra/` | ✅ Siap | `docker-compose.yml` (PostgreSQL 16 + Keycloak 26 + profile `full` BE/FE), `realm-export.json` |
| Backend | `Project/backend/` | ✅ Sprint 1A selesai | M1 `auth` (F01–F02 Dynamic RBAC + `KeycloakAdminService`), M2 `building` (F03–F04 + saklar 6 modul), M3 `room` (F05), M4 `lease` (F06 anti-bentrok `pg_advisory_xact_lock` + `PESSIMISTIC_WRITE` + F07 `occupancy-dashboard`), Migration #2 + seed 29 permissions; **build/lint 0 error, 9/9 suite (24/24 test) lulus** |
| Frontend | `Project/frontend/` | ✅ Sprint 1B selesai | Flutter Web `3.41.2` Clean Architecture: `AppShellScaffold` + **Building Switcher**, `BuildingsPage` (F03–F04 + 6 saklar modul), `RoomsPage` (F05), `DashboardHomePage` (F07 KPI & denah unit), `OccupanciesPage` (F06 transisi state machine), `CatalogBookingPage` (portal pemesanan penghuni), `RbacPage` (F02 Role Builder & staf), `ProfilePage` (F01); **`flutter analyze` 0 issue, 3/3 widget test lulus, `flutter build web --release --no-web-resources-cdn` sukses** |
| Legacy | `_legacy/` | 📦 Arsip (gitignored) | Kode Laravel + Flutter lama sebagai referensi lokal |

## Next

1. Nyalakan Docker daemon (OrbStack) dan jalankan uji coba live *end-to-end* Sprint 1 (6 skenario: Owner, Gedung & Kebijakan, Kamar, Dynamic RBAC, Resident booking, serta Skenario E tanpa Finance & isolasi tenant).
2. Setelah uji coba live Sprint 1 terverifikasi, masuk **Sprint 2**: Modul `finance` (`invoices`, `payments`, `fines`, `expenses`, `refund_requests`, Two-Phase DP, Midtrans SNAP & webhook idempoten).
