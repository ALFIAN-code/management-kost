# Arsitektur Kode — Hub Project

**Terakhir diupdate:** 2026-11-28

## Overview

Implementasi *from scratch* **Sistem Manajemen Rumah Kost Multi-Gedung** dengan arsitektur **Modular Monolith** (ADR-011, ADR-012, ADR-014, ADR-015, ADR-016):
- **Backend (`Project/backend/`):** NestJS (TypeScript) + MikroORM + PostgreSQL 16 + Keycloak OIDC (AuthN-only via JWKS).
- **Frontend (`Project/frontend/`):** Flutter Web (SDK 3.41.x) dengan BLoC, GetIt, AutoRoute, Dio, dan Clean Architecture per modul (`lib/modules/<modul>/{data,domain,presentation}`).
- **Infra (`Project/infra/`):** Docker Compose untuk PostgreSQL, Keycloak, backend, dan frontend.

## Daftar Modul (10 Modul — ADR-015)

| Tipe | Modul | Tabel Utama / Tanggung Jawab |
|---|---|---|
| Core (`M1`) | `auth` | `users`, `user_profiles`, `roles`, `permissions`, `user_roles`, `role_permissions` (Dynamic RBAC per gedung) |
| Core (`M2`) | `building` | `buildings`, `building_settings` (kebijakan booking/DP/refund + saklar 6 modul opsional) |
| Core (`M3`) | `room` | `room_types`, `rooms`, `room_images` |
| Core (`M4`) | `lease` | `occupancies`, `occupancy_members` + Occupancy Dashboard |
| Opsional (`O1`) | `finance` | `invoices`, `payments`, `fines`, `expenses`, `refund_requests` + `MidtransAdapter` |
| Opsional (`O2`) | `maintenance` | `damage_reports`, `damage_report_logs`, `maintenance_schedules` |
| Opsional (`O3`) | `inventory` | `inventories`, `room_inventories` |
| Opsional (`O4`) | `guest` | `guests` |
| Opsional (`O5`) | `notification` | `notification_logs` + `WhatsAppAdapter` / `EmailAdapter` |
| Opsional (`O6`) | `ai-assistant` | MCP Server JSON-RPC 2.0 (*stateless read-only* lewat `QueryGateway`) |

## Keputusan Implementasi UI & Storage Terkini (2026-11-28)

1. **Nested Persistent Shell (`AppLayoutRoute`):** Seluruh rute terautentikasi di `Project/frontend/lib/core/router/app_router.dart` berada di bawah `AppLayoutRoute` (`app_layout_page.dart`) dengan `KostShellScope` + `AutoRouter()`, sehingga sidebar kiri (`256px ↔ 76px`) dan topbar global (`BuildingSwitcher`, badge scope/user, keluar) tetap statis sementara hanya area konten kanan yang bertransisi *fade*.
2. **Menu Terpadu Berbasis Permission (Tanpa Pemisahan Role Menu):** Menu `Kamar` (`/rooms`, `/rooms/add`, `/rooms/:id`, `/rooms/:id/edit`) dan `Kontrak Sewa` (`/occupancies`) dipakai bersama oleh Pemilik, Pengelola, maupun Penghuni. Perbedaan tampilan & aksi sepenuhnya dikendalikan izin granular RBAC (`room:read`, `room:write`, `room:delete`, `occupancy:read`, `occupancy:approve`, `occupancy:assign`). Fitur batch input kamar (`POST /rooms/batch`), manajemen `Tipe Kamar`, dan unggah/hapus foto unit terintegrasi di modul yang sama.
3. **`TODO(storage)` Media Foto Kamar (Local Disk → Object Storage):** Saat ini unggah foto kamar (`POST /rooms/:id/images/upload`) masih disimpan ke disk lokal server (`uploads/rooms/`) dan disajikan lewat static prefix `/uploads/` pada mode prototipe/dev. **Rencana migrasi produksi:** pindahkan ke Object Storage S3-compatible (**MinIO / Cloudflare R2 / AWS S3**) menggunakan pre-signed URL / streaming adapter agar *stateless* di multi-instance container.

## Rujukan Kontrak

| Topik | Dokumen Acuan |
|---|---|
| Global Hub & Stack | [Docs/00_overview/ARCHITECTURE.md](../../Docs/00_overview/ARCHITECTURE.md), [Docs/00_overview/STACK.md](../../Docs/00_overview/STACK.md) |
| Kontrak REST API | [Docs/02_reference/API_STYLE.md](../../Docs/02_reference/API_STYLE.md) |
| Skema 22 Tabel DB | [Docs/02_reference/DATABASE_SCHEMA.md](../../Docs/02_reference/DATABASE_SCHEMA.md) |
| Komunikasi Antar-Modul | [Docs/02_reference/INTEGRASI_ANTAR_MODUL.md](../../Docs/02_reference/INTEGRASI_ANTAR_MODUL.md) |
