# Project State — Kode

**Terakhir diupdate:** 2026-11-28
**Fase:** **Sprint 1 (A & B) terverifikasi penuh (Unit Test + Live E2E + Browser UI QA)** — siap lanjut ke **Sprint 2 (`finance` + Midtrans)**.

## Status Komponen

| Komponen | Path | Status | Catatan |
|---|---|---|---|
| Infra | `Project/infra/` | ✅ Aktif | `kost-postgres` (`:5432`) & `kost-keycloak` (`:8080`, realm `kost-management`, tema login custom `kostflow`) terverifikasi live |
| Backend | `Project/backend/` | ✅ Sprint 1A terverifikasi | M1 `auth` (F01–F02 Dynamic RBAC + `KeycloakAdminService`), M2 `building` (F03–F04 + saklar 6 modul), M3 `room` (F05), M4 `lease` (F06 anti-bentrok `pg_advisory_xact_lock` + `PESSIMISTIC_WRITE` + F07 `occupancy-dashboard`), Migration #2 + seed 29 permissions; bugfix `tsconfig.build.json` & `BuildingService.updateSettings`; **build/lint 0 error, 11/11 suite (49/49 test) lulus**, 8/8 E2E API live (`:3001`) lulus |
| Frontend | `Project/frontend/` | ✅ Sprint 1B + KostFlow UI | Flutter Web `3.41.2` Clean Architecture bertema **KostFlow** (Light/Dark `KostPalette`, expandable sidebar `256↔76px`, split SSO login, papan Kanban 3 kolom + modal detail kamar, Role Builder 2 kolom, validasi durasi sewa real-time); **`flutter analyze` 0 issue, 24/24 unit & widget test lulus**, `flutter build web` sukses |
| Legacy | `_legacy/` | 📦 Arsip (gitignored) | Kode Laravel + Flutter lama sebagai referensi lokal |

## Next

1. Lanjut **Sprint 2**: Modul `finance` (`invoices`, `payments`, `fines`, `expenses`, `refund_requests`, Two-Phase DP, Midtrans SNAP & webhook idempoten).
2. Opsional: polish minor UI Sprint 1 (spasi ikon switcher, label kode kamar/penghuni pada kartu `/occupancies`, deduplikasi label role ganda pada `/rbac`).
