# Skema Database — Sistem Manajemen Kost Multi-Gedung (22 Tabel Domain)

> Sumber kebenaran visual dan relasi: [`PA/docs/System design/04-ERD/erd_sistem_dinamis.html`](../../PA/docs/System%20design/04-ERD/erd_sistem_dinamis.html).
> Mengacu pada **ADR-012** (PostgreSQL), **ADR-014** (21 tabel awal), **ADR-015** (`user_roles` per gedung), dan **ADR-016** (`refund_requests` + kolom konfigurasi lengkap → **22 tabel domain**).

**Terakhir diupdate:** 2026-11-28
**RDBMS & ORM:** PostgreSQL 16 + MikroORM (`@mikro-orm/postgresql`)

## 1. Aturan Arsitektur Basis Data

1. **Shared Database, Row-Level Scoping:** Seluruh modul berbagi satu basis data PostgreSQL. Setiap tabel domain operasional wajib memiliki kolom `building_id` (UUID terindeks) untuk isolasi data per gedung.
2. **Zero Cross-Module Physical FK:** Relasi `FOREIGN KEY` fisik hanya diizinkan di dalam modul yang sama (*intra-modul*). Relasi lintas modul wajib berupa *soft-reference* (kolom UUID terindeks tanpa constraint FK fisik) agar modul opsional dapat dinyalakan/dimatikan tanpa konflik integritas.
3. **Tipe Data Standar:**
   - Primary key: `uuid`
   - Nilai finansial: `NUMERIC(14,2)`
   - Waktu: `TIMESTAMPTZ` (semua tabel memiliki `created_at` dan `updated_at`)
   - Data semi-terstruktur: `JSONB` (mis. `room_types.facilities`)

## 2. Inventaris 22 Tabel Domain (9 Modul Pemilik Data + O6 Stateless)

| Modul | Sifat | Tabel | Catatan Kunci |
|---|---|---|---|
| **M1 `auth`** | Core | `users`, `user_profiles`, `roles`, `permissions`, `user_roles`, `role_permissions` | `users.keycloak_sub` (UK); `user_roles` memiliki `id` PK, `building_id` (nullable `>buildings`), dan partial unique index PostgreSQL (`WHERE building_id IS NULL` dan `WHERE building_id IS NOT NULL`). |
| **M2 `building`** | Core | `buildings`, `building_settings` | `buildings.code` (UK). `building_settings` menyimpan `booking_policy`, `min_rental_months`, `booking_fee_mode`, `dp_amount`, `dp_expiry_hours`, `settlement_lead_days`, `cancellation_grace_days`, `cancellation_fee_type`, `cancellation_fee_value`, `late_cancellation_policy`, 6 saklar modul (`is_finance_active`, `is_maintenance_active`, `is_guest_active`, `is_inventory_active`, `is_notification_active`, `is_ai_active`), `curfew_time`, `fine_daily_rate`, `auto_invoice_lead_days`. |
| **M3 `room`** | Core | `room_types`, `rooms`, `room_images` | `rooms` menyimpan `room_number`, `floor`, `capacity`, `physical_status` (`available`/`under_maintenance`), `base_price`. Terpisah dari jadwal huni. |
| **M4 `lease`** | Core | `occupancies`, `occupancy_members` | `occupancies.status` mengikuti state machine ADR-016 (`pending_approval`, `pending_payment`, `reserved`, `active`, `completed`, `rejected`, `expired`, `cancelled`). Mutasi anti-bentrok memakai `SELECT ... FOR UPDATE`. |
| **O1 `finance`** | Opsional | `invoices`, `payments`, `fines`, `expenses`, `refund_requests` | `invoices.type` (`DP`/`SETTLEMENT`/`RECURRING`/`FINE`), status (`unpaid`/`paid`/`overdue`/`cancelled`/`refunded`). `refund_requests` menyimpan pengajuan pembatalan, rekening bank tujuan, potongan, persetujuan, dan `proof_url`. |
| **O2 `maintenance`** | Opsional | `damage_reports`, `damage_report_logs`, `maintenance_schedules` | FK fisik hanya intra-modul (`damage_report_logs → damage_reports`). |
| **O3 `inventory`** | Opsional | `inventories`, `room_inventories` | `inventories.item_code` (UK), `room_inventories.room_id` (`>rooms`). |
| **O4 `guest`** | Opsional | `guests` | Buku tamu per gedung/hunian + `overnight_stay` & `stay_fee`. |
| **O5 `notification`** | Opsional | `notification_logs` | Log pengiriman WhatsApp/Email otomatis & pengingat manual. |
| **O6 `ai-assistant`** | Opsional | *(tidak menambah tabel)* | Beroperasi *stateless* & *read-only* lewat `QueryGateway` dengan filter `building_id`. |

## 3. Aturan Migration untuk AI / Developer

- Migration ditulis dan dijalankan per modul / terpusat melalui MikroORM CLI (`npx mikro-orm migration:create` / `migration:up`).
- Setiap perubahan skema final wajib disetujui user (L1) dan disinkronkan ke `erd_sistem_dinamis.html` + `DECISIONS.md`.
