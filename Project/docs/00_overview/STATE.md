# Project State — Kode

**Terakhir diupdate:** 2026-11-28
**Fase:** **Sprint 1 (A & B) terverifikasi penuh (Unit Test + Live E2E + Browser UI QA)** — siap lanjut ke **Sprint 2 (`finance` + Midtrans)**.

## Status Komponen

| Komponen | Path | Status | Catatan |
|---|---|---|---|
| Infra | `Project/infra/` | ✅ Aktif | `kost-postgres` (`:5432`) & `kost-keycloak` (`:8080`, realm `kost-management`, tema login custom `kostflow`) terverifikasi live |
| Backend | `Project/backend/` | ✅ Sprint 1A terverifikasi | M1 `auth` (F01–F02 Dynamic RBAC + `KeycloakAdminService`), M2 `building` (F03–F04 + saklar 6 modul), M3 `room` (F05 + `batch` + `catalog/:id` + multipart local upload `uploads/rooms/` dgn `TODO(storage)` MinIO/S3), M4 `lease` (F06 anti-bentrok + F07 dashboard + enriched `roomNumber`/`residentName`); **build/lint 0 error, 11/11 suite (52/52 test) lulus** |
| Frontend | `Project/frontend/` | ✅ Sprint 1B + KostFlow UI | Flutter Web `3.41.2` Clean Architecture bertema **KostFlow** dgn persistent nested `AppLayoutRoute` (`KostShellScope` + `AutoRouter()`), halaman SSO split-amber responsif desktop/mobile, modul `Kamar` (`/rooms`, `/rooms/add`, `/rooms/:id`, `/rooms/:id/edit`) & `Kontrak Sewa` (`/occupancies`) terpadu berbasis izin, back button standar kiri header, form kebijakan gedung 3 sub-seksi berlabel human-friendly + penjelasan opsi, edit gedung & RBAC; **`flutter analyze` 0 issue, 28/28 unit & widget test lulus**, `flutter build web` sukses |
| Legacy | `_legacy/` | 📦 Arsip (gitignored) | Kode Laravel + Flutter lama sebagai referensi lokal |

## Next

1. Uji coba interaktif manual di browser pada `http://localhost:8081` (nested sidebar statis, kamar satuan/batch/upload foto, kontrak terpadu, edit gedung & RBAC).
2. Lanjut **Sprint 2**: Modul `finance` (`invoices`, `payments`, `fines`, `expenses`, `refund_requests`, Two-Phase DP, Midtrans SNAP & webhook idempoten).
3. Migrasi storage foto lokal `uploads/rooms/` ke **MinIO / Object Storage S3-compatible** (`TODO(storage)`).
