# Project State — Kode

**Terakhir diupdate:** 2026-11-28
**Fase:** **Sprint 1A (Backend 4 Modul Core) selesai**; berikutnya **Sprint 1B (Frontend Flutter Web 4 Modul Core)** lalu uji coba live end-to-end.

## Status Komponen

| Komponen | Path | Status | Catatan |
|---|---|---|---|
| Infra | `Project/infra/` | ✅ Siap | `docker-compose.yml` (PostgreSQL 16 + Keycloak 26 + profile `full` BE/FE), `realm-export.json` |
| Backend | `Project/backend/` | ✅ Sprint 1A selesai | M1 `auth` (F01–F02 Dynamic RBAC + `KeycloakAdminService` + auto-bootstrap owner & resident), M2 `building` (F03–F04 CRUD + `building_settings` + saklar 6 modul), M3 `room` (F05 tipe/unit/foto + event `room.count_changed`), M4 `lease` (F06 booking anti-bentrok `pg_advisory_xact_lock` + `PESSIMISTIC_WRITE` + state machine ADR-016 + F07 `occupancy-dashboard`), Migration #2 + seed 29 granular permissions; **build/lint 0 error, 9/9 test suite (24/24 test) lulus, 0 cross-module entity import** |
| Frontend | `Project/frontend/` | 🟡 Fondasi Sprint 0 | Shell OIDC + AuthBloc siap; menunggu implementasi Sprint 1B (Building Switcher, Dashboard F07, Master Kamar, Pengajuan Sewa, RBAC & Staf) |
| Legacy | `_legacy/` | 📦 Arsip (gitignored) | Kode Laravel + Flutter lama sebagai referensi lokal |

## Next

1. Kerjakan **Sprint 1B**: antarmuka Flutter Web untuk 4 Modul Core + Building Switcher + Dashboard F07.
2. Setelah Sprint 1B selesai, nyalakan OrbStack lalu jalankan uji coba live end-to-end Sprint 1.
