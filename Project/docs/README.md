# Dokumentasi Project — Hub Kode

Folder `Project/docs/` adalah **HUB KODE** untuk implementasi *from scratch* pada monorepo:
- `Project/backend/` — NestJS + MikroORM + PostgreSQL 16 (Modular Monolith)
- `Project/frontend/` — Flutter Web (BLoC + Clean Architecture per modul)
- `Project/infra/` — Docker Compose (PostgreSQL, Keycloak OIDC, Backend, Frontend)

> **Catatan:** Arsip kode lama (Laravel + Flutter versi awal) telah dipindahkan ke `_legacy/` (*gitignored*) hanya sebagai referensi dan tidak ikut di-build atau di-push.

```text
Project/
├── docs/                              # HUB KODE (kamu di sini)
│   ├── 00_overview/ARCHITECTURE.md
│   ├── 00_overview/STATE.md
│   └── 03_logs/PROGRESS_LOG.md
├── backend/                           # NestJS Modular Monolith (Sprint 0 Bagian C)
├── frontend/                          # Flutter Web Clean Architecture (Sprint 0 Bagian C)
└── infra/                             # Docker Compose & Keycloak Realm (Sprint 0 Bagian C)
```
