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
| Frontend Mobile (Penghuni) | Flutter 3.8.1, Dart 3.8.1, BLoC 9.1, GetIt 8.2, AutoRoute 11.1, Dio 5.9, flutter_secure_storage 10 | Clean Architecture (Presentation, Domain, Data) |
| Frontend Web (Semua Peran) | Flutter Web (single codebase dengan Flutter Mobile) | Clean Architecture, Multi-Tenant Switcher, Chat AI MCP |
| Backend | Laravel 11, PHP 8.2, nwidart/laravel-modules 12, Spatie Permission 6.23, Midtrans 2.6, Scramble 0.13 | Modular Monolith (3-Tier, Event-Driven, Module Gateway, MCP Server) |
| Database | MySQL (MVCC, ACID), Eloquent ORM | Skema Multi-Tenant (`buildings`, `building_id` row-level scoping) |
| Auth & Tenancy | Keycloak OIDC IAM + Laravel Sanctum + Spatie RBAC + TenantResolver | SSO terpusat, stateless JWKS verify, tenant-aware RBAC |
| AI Integration | Model Context Protocol (MCP) JSON-RPC Server | Read-only tool execution (laporan, okupansi, maintenance) |
| Payment | Midtrans Payment Gateway | Tagihan otomatis, verifikasi via callback, idempotency |
| Notifikasi | Fonnte / Open-WA (Node.js) + in-app/Email/WhatsApp | Modul Notification |
| Infra | Docker, nginx, Vite, Laravel Pail |  |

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
└── Project/                           # KODE
    ├── docs/                          # Hub Project (pointer backend+fe)
    ├── backend-wismaamalgorontalo/
    │   ├── KNOWLEDGE_BASE.md          # sumber, akan di-adopt
    │   ├── modules_statuses.json      # Room, Resident, Finance, Maintenance, Auth, Inventory...
    │   ├── Modules/
    │   └── docs/                      # Docs Backend
    └── fe_wisma_amal_gorontalo/
        ├── CLEAN_ARCHITECTURE_GUIDELINE.md
        ├── lib/ (core, data, domain, presentation)
        └── docs/                      # Docs Frontend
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
| Keycloak IAM | Single Sign-On (SSO), OpenID Connect Identity Provider, Social Identity Broker | OIDC / JWKS (RS256) | `PA/latex/chapters/bab2.tex` |
| Midtrans | Payment gateway, Snap token, callback settlement | Server Key | `Project/backend/docs/02_reference/midtrans.md` |
| Open-WA / Fonnte | Notifikasi WhatsApp otomatis (tagihan, jatuh tempo) | API Key | `Project/backend/docs/02_reference/notifikasi.md` |
| Scramble | Auto API docs `/docs/api` | Sanctum | `Project/backend/docs/02_reference/api-reference.md` |

## Environment Variables Penting

| Variable | Fungsi | Wajib? |
|---|---|---|
| `APP_KEY`, `DB_*` | Laravel core + MySQL | Ya |
| `MIDTRANS_SERVER_KEY`, `MIDTRANS_CLIENT_KEY` | Payment | Ya (Finance) |
| `SANCTUM_STATEFUL_DOMAINS` | Auth SPA | Ya |
| `OPENWA_API_URL` | Notifikasi WA | Opsional |

> Cara setup env ada di `Docs/01_guides/GETTING_STARTED.md` dan `Project/backend/.env.example`.

## Catatan Penting untuk AI / Dev Baru

- **Jangan buat file docs baru tanpa L1.** Federasi sudah ada: tiap edit harus update `Docs/03_logs/PROGRESS_LOG.md` + `Docs/00_overview/STATE.md`.
- **Source-first untuk PA:** klaim di `PA/latex/chapters/bab*.tex` wajib jejak ke `Project/backend/Modules/*`, `Project/fe/lib/*`, atau entri `PA/latex/refs/references.bib`. Tanpa bukti -> `[CODE EVIDENCE NEEDED]`.
- **Status sebenarnya** ada di `Project/backend/modules_statuses.json` (Room, Resident, Finance, Maintenance, Inventory aktif).
- **Istilah konsisten** lihat `Docs/01_guides/GLOSSARY.md` (Wisma Amal, Modulith, Penghuni vs Pengelola).
- **Scrum 4 sprint** Maret-Juni 2025: Login → Kamar/Reservasi → Penghuni → Keuangan/Operasional. Lihat `Docs/01_guides/WORKFLOW.md`.
