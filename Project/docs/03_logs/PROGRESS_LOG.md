# Progress Log — Project

---

## [2026-11-28 17:52] Reset Hub `Project/docs/` ke Arsitektur Baru (NestJS + MikroORM + Flutter Web)

**Status:** Selesai
**Dikerjakan:**
- Mereset `Project/docs/README.md`, `Project/docs/00_overview/ARCHITECTURE.md`, dan `Project/docs/00_overview/STATE.md` agar mencerminkan proyek *build from scratch* di `Project/backend/` (NestJS + MikroORM + PostgreSQL), `Project/frontend/` (Flutter Web Clean Architecture), dan `Project/infra/` (Docker Compose + Keycloak), sementara kode lama berada di `_legacy/`.
**Dokumen yang diupdate:**
- `Project/docs/README.md`
- `Project/docs/00_overview/ARCHITECTURE.md`
- `Project/docs/00_overview/STATE.md`
- `Project/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Lanjut ke Sprint 0 Bagian C: scaffolding `Project/infra/`, `Project/backend/`, dan `Project/frontend/`.

---

## [2026-10-21 20:05] Terjemahan Bahasa Inggris FE & BE, Perbaikan Safari (Local CanvasKit), & Redeploy Server

**Status:** Selesai
**Dikerjakan:**
- Terjemahkan seluruh UI frontend ke Bahasa Inggris (120+ file, 0 error pada flutter analyze).
- Lokalisasi data backend (seeder landing settings, feature toggles, roles, permissions, fines, dummy rooms/users).
- Fix bug blank page Safari dengan build `--no-web-resources-cdn` agar CanvasKit dimuat lokal.
- Re-seed database di container Docker live dan redeploy container frontend web di server CachyOS.
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `Project/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Pengujian interaktif end-to-end fitur via browser.

---

## [2025-09-19 23:50] Init Project/docs federated

**Status:** Selesai
**Dikerjakan:**
- Buat `Project/docs/` hub + `backend/docs/` + `fe/docs/` struktur
- Adopt `KNOWLEDGE_BASE.md` & `CLEAN_ARCHITECTURE_GUIDELINE.md` sebagai sumber (tanpa duplikasi)
**Belum selesai / next steps:**
- Isi `backend/docs/modules/*.md` detail per modul dari kode
- Audit frontend vs guideline
