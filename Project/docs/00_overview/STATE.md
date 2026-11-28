# Project State — Kode

**Terakhir diupdate:** 2026-11-28
**Fase:** Sprint 0 (Fondasi) — Bagian A (repo & `_legacy/`) dan Bagian B (ADR-015/016, ERD 22 tabel, kontrak stack/API) selesai; siap menuju Bagian C (*scaffolding* `Project/infra`, `Project/backend`, `Project/frontend`).

## Status Komponen

| Komponen | Path | Status | Catatan |
|---|---|---|---|
| Infra | `Project/infra/` | ⚪ Belum di-scaffold | Target Sprint 0 Bagian C: `docker-compose.yml` (PostgreSQL 16 + Keycloak) + export realm |
| Backend | `Project/backend/` | ⚪ Belum di-scaffold | Target Sprint 0 Bagian C: NestJS + MikroORM + JWKS guard + `TenantScopeGuard` + `ModuleRegistry` + EventBus |
| Frontend | `Project/frontend/` | ⚪ Belum di-scaffold | Target Sprint 0 Bagian C: Flutter Web Clean Architecture + OIDC login + shell layout |
| Legacy | `_legacy/` | 📦 Arsip (gitignored) | Kode Laravel + Flutter lama sebagai referensi lokal |

## Next

1. Laksanakan Sprint 0 Bagian C: scaffolding `Project/infra/`, `Project/backend/`, dan `Project/frontend/` hingga login Keycloak → `GET /api/v1/auth/me` berjalan.
2. Masuk Sprint 1: implementasi 4 modul Core (`auth`, `building`, `room`, `lease`) + Dashboard hunian (Skenario E).
