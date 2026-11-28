# Arsitektur Sistem — Federated Hub

**Terakhir diupdate:** 2026-11-28
**Stack aktif:** lihat `STACK.md` di folder yang sama
**Scope:** `PA-Management-kost` (PA skripsi + Project sistem)

## Overview

**Arsitektur Modular Monolithic Berbasis Event-Driven untuk Sistem Informasi Manajemen Rumah Kost Terintegrasi** (Studi Kasus: **Wisma Amal Gorontalo**). Proyek akhir Teknik Informatika PENS yang merefaktorisasi 4 proyek akhir terpisah (Juni 2025) menjadi sistem terintegrasi utuh dengan **10 modul terenkapsulasi (4 Core + 6 Opsional termasuk `O6 · AI / MCP Assistant`)**. Mengelola hunian sementara (kost) untuk 3 peran: **Pemilik (Owner), Pengelola (Admin), Penghuni/Calon Penghuni**.

Dokumentasi skripsi (PA) terpusat pada `PA/latex/` (Source of Truth naskah) serta `PA/docs/System design/` (Source of Truth desain & diagram), dan kode (Project) difederasi via hub ini.

> Ringkasan 1 halaman ada di `STATE.md`. Detail per domain ada di `Project/docs/modules/*`, naskah PA aktif ada di `PA/latex/`, desain & diagram di `PA/docs/System design/`, dan arsip Markdown lama di `PA/old-files/archive-markdown-modules/`.

## Tech Stack

| Layer | Teknologi | Catatan |
|---|---|---|
| Frontend Web (Utama) | Flutter Web (SDK 3.41.x), Dart, BLoC, GetIt, AutoRoute, Dio | Clean Architecture per modul (`lib/modules/*`), Multi-Tenant Switcher, Chat AI MCP |
| Frontend Mobile | Flutter (single codebase — *expansion readiness*) | Berbagi arsitektur Clean Architecture dengan target web-first |
| Backend | NestJS (TypeScript), MikroORM, `@nestjs/event-emitter`, `@nestjs/schedule`, `@nestjs/swagger` | Modular Monolith (10 Modul Terenkapsulasi, Event-Driven, Module Gateway, MCP Server) |
| Database | PostgreSQL 16 (MVCC, ACID, `NUMERIC`, `JSONB`, partial index) | Skema Multi-Tenant 22 tabel domain (`buildings`, `building_id` row-level scoping) |
| Auth & Tenancy | Keycloak OIDC IAM (AuthN) + PostgreSQL Dynamic RBAC (AuthZ) + `TenantScopeGuard` | Stateless JWKS verify (`sub` → `users`), role/permission per gedung di `user_roles` |
| AI Integration | Model Context Protocol (MCP) JSON-RPC 2.0 Server | Modul `O6` read-only via `QueryGateway` (laporan, okupansi, maintenance) |
| Payment | Midtrans Payment Gateway (SNAP + Webhook) | Diisolasi lewat `MidtransAdapter` (Two-Phase Invoicing, idempotency) |
| Notifikasi | WhatsApp Gateway + Email SMTP | Diisolasi lewat `WhatsAppAdapter` & `EmailAdapter` (Modul `notification`) |
| Infra | Docker & Docker Compose (`Project/infra/`) | PostgreSQL, Keycloak, NestJS backend, Flutter Web |

> Aturan spesifik per stack ada di `STACK.md`. Jangan duplikasi di sini.

## Struktur Folder Federated

```
PA-Management-kost/
├── Docs/                              # HUB GLOBAL (kamu di sini)
│   ├── 00_overview/
│   │   ├── ARCHITECTURE.md            # index federasi ini
│   │   ├── STATE.md                   # ringkasan 1 halaman
│   │   └── STACK.md                   # fullstack Laravel+Flutter
│   ├── 01_guides/
│   │   ├── GLOSSARY.md
│   │   ├── CONVENTIONS.md
│   │   └── WORKFLOW.md                # Scrum 4 sprint
│   ├── 02_reference/
│   │   ├── API_STYLE.md               # pointer ke backend
│   │   ├── DATABASE_SCHEMA.md         # pointer ke ERD global
│   │   └── INTEGRASI_ANTAR_MODUL.md   # aturan komunikasi modul
│   ├── 03_logs/
│   │   ├── PROGRESS_LOG.md
│   │   ├── DECISIONS.md               # ADR global
│   │   └── CHANGELOG.md
│   └── modules/                       # pointer high-level
│       ├── wisma-core.md
│       ├── room-reservation.md
│       ├── resident-guest.md
│       ├── finance-midtrans.md
│       └── operational-maintenance.md
│
├── PA/                                # SKRIPSI
│   ├── latex/                         # SOURCE OF TRUTH NASKAH AKTIF (buku-pa-pens-latex)
│   │   ├── chapters/bab1.tex..bab5.tex
│   │   ├── refs/references.bib
│   │   ├── assets/diagrams/
│   │   └── scripts/figures_to_images.py
│   ├── master/                        # PDF Master acuan awal (Naskah Proyek Akhir 1.0.pdf)
│   ├── old-files/                     # 4 PDF proposal lama + archive-markdown-modules/ (arsip read-only)
│   └── docs/                          # Docs panduan, log, & desain sistem PA
│       ├── 00_overview/
│       ├── 01_guides/PANDUAN_PENULISAN.md
│       ├── 02_reference/DAFTAR_PUSTAKA.md, TABEL_JURNAL.md, TEMPLATE_BASELINE.md
│       ├── 03_logs/
│       └── System design/             # SOURCE OF TRUTH DESAIN & DIAGRAM
│           ├── DAFTAR_FITUR.md        # Spesifikasi 17 Fitur (F01–F17)
│           └── 02-BPMN/               # Alur Proses Bisnis Terisolasi (01–10)

│
└── Project/                           # KODE (build from scratch, Sprint 0)
    ├── docs/                          # Hub Project (akan di-reset untuk stack baru)
    ├── backend/                       # (rencana) NestJS modular monolith
    ├── frontend/                      # (rencana) Flutter Web
    └── infra/                         # (rencana) docker-compose, realm Keycloak
_legacy/                               # Project lama Laravel + Flutter, di-gitignore, referensi saja
```

## Alur Data / Flow Modular Dinamis (ADR-008 & ADR-009)

```mermaid
flowchart TD
  subgraph CONSUMERS [Consumer Layer - Klien Sistem]
    UserClient[Pengguna Manusia\nWeb & Mobile App]
    AIClient[Asisten AI / LLM Host\nClaude / ChatGPT / Agen]
  end

  subgraph ADAPTERS [Interface Adapter Layer]
    REST[REST API Controllers\nHTTP JSON Envelope]
    MCP[MCP Server Adapter\nJSON-RPC 2.0 Read-Only - ADR-009]
  end

  UserClient --> REST
  AIClient --> MCP

  REST --> CORE
  REST -.-> OPTIONAL
  MCP -->|Read-only Query| CORE
  MCP -.->|Read-only Query| OPTIONAL

  subgraph CORE [CORE MODULES - Domain Bisnis Wajib]
    UserAccess[User & Access Control\nDynamic RBAC]
    Property[Property & Building\nMulti-Gedung]
    Room[Room Management\nKatalog Fisik & Kapasitas]
    Schedule[Occupancy & Schedule\nAlokasi Orang & Waktu]
    Dashboard[Occupancy Dashboard\nMonitoring Real-time]
  end

  subgraph OPTIONAL [OPTIONAL MODULES - Plug & Play per Gedung]
    Finance[Finance & Billing\nTagihan, Bayar, Pengeluaran]
    Maint[Maintenance & Facility\nLaporan & Jadwal Servis]
    Inventory[Asset & Inventory\nBarang per Kamar/Gedung]
    Guest[Guest Logging\nBuku Tamu]
    Notif[Notification Service\nWA / Email Gateway]
  end

  Property --> Room
  UserAccess --> Schedule
  Room --> Schedule
  Schedule --> Dashboard
  Schedule -.->|Event: OccupancyCreated| Finance
  Room -.->|Status Kamar| Maint
  Room -.->|Aset Ruang| Inventory
  Schedule -.->|Kunjungan Tamu| Guest
  Finance -.->|Event: Tagihan/Lunas| Notif
```

## Daftar Modul (Index Federasi Dinamis — 10 Modul: 4 Core + 6 Opsional)

> **Aturan modular:** Sistem didesain *technology-agnostic* dan *as dynamic as possible* (lihat `PA/latex/chapters/bab3.tex` & `PA/docs/System design/DAFTAR_FITUR.md`).
> - **4 Modul Core (Wajib):** Selalu aktif di semua skenario properti (kost, asrama, mes, pondok), dilengkapi tampilan `Occupancy Dashboard`.
> - **6 Modul Opsional (Plug & Play):** Dapat diaktifkan/dinonaktifkan per gedung (`Finance`, `Maintenance`, `Inventory`, `Guest`, `Notification`, dan `O6 · AI / MCP Assistant`).

### Modul Core (Wajib)

| Modul | Domain | Tanggung Jawab Utama | Sifat |
|---|---|---|---|
| **User & Access Control** | Core (`M1`) | Akun, biodata, dan **Dynamic RBAC** (permission sets bawaan + pembuatan custom role dinamis). | Wajib |
| **Property & Building** | Core (`M2`) | Konfigurasi properti/gedung multi-lokasi dan kebijakan dasar gedung. | Wajib |
| **Room Management** | Core (`M3`) | Master data fisik unit kamar (lantai, nomor, tipe, kapasitas maksimal). Terpisah dari jadwal. | Wajib |
| **Occupancy & Schedule** | Core (`M4`) | Alokasi dinamis orang $\leftrightarrow$ kamar $\leftrightarrow$ rentang waktu huni, anti-bentrok kuota/jadwal, serta tampilan *Occupancy Dashboard* real-time. | Wajib |

### Modul Opsional (Plug & Play per Gedung)

| Modul | Domain | Tanggung Jawab Utama | Skenario Penggunaan |
|---|---|---|---|
| **Finance & Billing** | Opsional (`O1`) | Penerbitan tagihan (*invoice*), verifikasi pembayaran Midtrans SNAP/manual, *refund*, denda keterlambatan, dan pengeluaran operasional (*expenses*). | Aktif untuk kost/komersial; Nonaktif untuk asrama/mes/pondok gratis. |
| **Maintenance & Facility** | Opsional (`O2`) | Tiket laporan kerusakan fasilitas oleh penghuni dan jadwal perawatan rutin berkala fasilitas gedung. | Aktif jika properti membutuhkan sistem penanganan komplain & servis terjadwal. |
| **Asset & Inventory** | Opsional (`O3`) | Pencatatan aset barang per kamar/gedung dan kondisi kelayakannya. | Aktif jika properti mendata detail inventaris per unit. |
| **Guest Logging** | Opsional (`O4`) | Pencatatan buku tamu berkunjung/menginap + opsi penarikan tarif tamu jika Finance aktif. | Aktif jika properti memberlakukan pengawasan tamu ketat. |
| **Notification Service** | Opsional (`O5`) | Otomasi pengiriman pengingat tagihan/tiket ke kanal eksternal (WhatsApp/Email/SMS). | Aktif jika gateway pengiriman pesan dihubungkan. |
| **AI / MCP Assistant** | Opsional (`O6`) | Layanan kueri analitik *read-only* berbasis *Model Context Protocol* (JSON-RPC 2.0) melalui *Module Gateway* & penyaringan `building_id`, tanpa tabel transaksi tambahan. | Aktif jika pemilik/pengelola membutuhkan asisten analitik AI. |


## Integrasi Eksternal

| Service | Fungsi | Auth | Docs |
|---|---|---|---|
| Keycloak IAM | Autentikasi terpusat (login, registrasi, verifikasi email, lupa password) | OIDC / JWKS (RS256) | `PA/latex/chapters/bab2.tex`, `Docs/03_logs/DECISIONS.md` |
| Midtrans | Payment gateway, Snap token, callback settlement SHA-512 | Server Key (`MidtransAdapter`) | `Docs/02_reference/INTEGRASI_ANTAR_MODUL.md` |
| WhatsApp Gateway / SMTP | Notifikasi otomatis & pengingat manual (tagihan, jatuh tempo, tiket) | API Key / SMTP (`NotificationChannelPort`) | `Docs/02_reference/INTEGRASI_ANTAR_MODUL.md` |
| OpenAPI Swagger | Dokumentasi kontrak API otomatis `/api/docs` (`@nestjs/swagger`) | Bearer JWT | `Docs/02_reference/API_STYLE.md` |

## Environment Variables Penting

| Variable | Fungsi | Wajib? |
|---|---|---|
| `DATABASE_URL` (atau `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS`) | Koneksi PostgreSQL 16 (MikroORM) | Ya |
| `KEYCLOAK_ISSUER_URL`, `KEYCLOAK_JWKS_URI`, `KEYCLOAK_CLIENT_ID` | Verifikasi token JWT OIDC | Ya |
| `KEYCLOAK_ADMIN_BASE_URL`, `KEYCLOAK_ADMIN_CLIENT_ID`, `KEYCLOAK_ADMIN_CLIENT_SECRET` | Pembuatan akun staf oleh pemilik via backend | Ya |
| `MIDTRANS_SERVER_KEY`, `MIDTRANS_CLIENT_KEY`, `MIDTRANS_IS_PRODUCTION` | Integrasi pembayaran SNAP & webhook | Ya (jika Finance aktif) |
| `WHATSAPP_API_URL`, `WHATSAPP_API_KEY`, `SMTP_*` | Pengiriman notifikasi eksternal | Opsional (jika Notification aktif) |

> Cara setup env ada di `Docs/01_guides/GETTING_STARTED.md` dan `Project/infra/.env.example`.

## Catatan Penting untuk AI / Dev Baru

- **Jangan buat file docs baru tanpa L1.** Federasi sudah ada: tiap edit harus update `Docs/03_logs/PROGRESS_LOG.md` + `Docs/00_overview/STATE.md`.
- **Source-first untuk PA:** klaim di `PA/latex/chapters/bab*.tex` wajib jejak ke `Project/backend/src/modules/*`, `Project/frontend/lib/modules/*`, atau entri `PA/latex/refs/references.bib`. Tanpa bukti -> `[CODE EVIDENCE NEEDED]`.
- **Saklar modul aktif** dikelola per gedung melalui tabel `building_settings` (`is_finance_active`, `is_maintenance_active`, `is_inventory_active`, `is_guest_active`, `is_notification_active`, `is_ai_active`) dan dievaluasi oleh `ModuleRegistry`.
- **Istilah konsisten** lihat `Docs/01_guides/GLOSSARY.md` (Modulith, Pemilik vs Pengelola vs Penghuni).
- **Scrum 4 sprint:** Sprint 0 (Fondasi) → Sprint 1 (Core & RBAC) → Sprint 2 (Finance & Midtrans) → Sprint 3 (Operasional & Notif) → Sprint 4 (AI/MCP & Pengujian). Lihat `Docs/01_guides/WORKFLOW.md`.
