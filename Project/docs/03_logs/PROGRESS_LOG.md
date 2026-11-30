# Progress Log — Project

---

## [2026-11-30 13:33] Setup CI/CD GitHub Actions, Produksi CachyOS, & Cloudflare Tunnel

**Status:** Selesai (Menunggu token Self-Hosted Runner & `git push origin develop`)
**Dikerjakan:**
- Menambahkan `.github/workflows/ci-cd.yml` (parallel `backend-ci` & `frontend-ci`, `build-images` ke GHCR, dan `deploy-cachyos` via self-hosted runner).
- Memperbarui `Project/backend/{Dockerfile,package.json,package-lock.json}`, `Project/frontend/Dockerfile`, `Project/infra/docker-compose.prod.yml`, dan `realm-export.json`.
- Menyiapkan `/home/alfian/deploy/kostflow` (`kost-postgres` & `kost-keycloak` aktif), route Cloudflare Tunnel (`kost.allvvnt.my.id`, `api-kost.allvvnt.my.id`, `auth-kost.allvvnt.my.id`), serta `/home/alfian/actions-runner/`.
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`, `Project/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Registrasi token Self-Hosted Runner di `cachyos` dan `git push origin develop`.

---

## [2026-11-28 22:25] Redesain Halaman SSO Login Sesuai Mockup Responsif Desktop & Mobile

**Status:** Selesai
**Dikerjakan:**
- Merancang ulang `LoginPage` (`login_page.dart`) mengikuti mockup split-screen amber dengan ilustrasi vektor dua gedung kost pada desktop dan banner vertikal terskala pada mobile (`<860px`), dilengkapi tombol penuh `Masuk dengan SSO` dan *theme toggle*.
- Menambahkan verifikasi viewport desktop (`1280×800`) dan mobile (`390×844`) di `test/widget_test.dart`.
- Verifikasi: `flutter analyze` **0 issue**, `flutter test` **28/28 lulus**, `flutter build web --release` sukses (`:8081` live).
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`, `Project/docs/03_logs/PROGRESS_LOG.md`, `Project/docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Lanjut **Sprint 2** (`finance` + Midtrans) setelah pengguna selesai menginspeksi UI.
**Catatan/masalah:**
- Tidak ada overflow di ukuran desktop maupun mobile.

---

## [2026-11-28 22:22] Perbaikan Tema Login Keycloak, Tombol Back Standar, & Desain Kebijakan Gedung

**Status:** Selesai
**Dikerjakan:**
- Memperbaiki CSS PatternFly v5 tema `kostflow` (lebar kartu login 440px dan unified password input group `.pf-v5-c-input-group`), lalu restart `kost-keycloak`.
- Menambahkan tombol back standar di kiri judul (`AppShellScaffold.onBack`) pada `RoomDetailPage` dan `RoomFormPage`.
- Menata ulang `_SettingsSection` (`buildings_page.dart`) menjadi 3 sub-seksi terstruktur dengan label Bahasa Indonesia + penjelasan dinamis untuk seluruh opsi enum kebijakan gedung & disable otomatis field kondisional, serta menyamakan label enum di `rooms_page.dart` dan `room_detail_page.dart`.
- Memperbarui `pages_widget_test.dart`; `flutter analyze` **0 issue**, `flutter test` **27/27 lulus**, `flutter build web --release` sukses.
**Dokumen yang diupdate:**
- `Project/docs/00_overview/STATE.md`, `Project/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Lanjut ke **Sprint 2** (`finance` + Midtrans) setelah pengguna selesai mengecek UI.
**Catatan/masalah:**
- Jawaban teknis 1 akun multi-role dicatat untuk diskusi pengujian RBAC.

---

## [2026-11-28 22:10] Penyatuan Modul Kamar & Kontrak Berbasis Izin, Nested Sidebar Statis, & Upload Foto Lokal

**Status:** Selesai
**Dikerjakan:**
- Menerapkan nested persistent shell (`AppLayoutRoute` + `KostShellScope` + `AutoRouter()`) pada `Project/frontend/` sehingga sidebar dan topbar global tidak ikut re-render saat navigasi antar halaman.
- Menyatukan menu & halaman `Kamar` (`/rooms`, `/rooms/:id`, `/rooms/add`, `/rooms/:id/edit`) serta `Kontrak Sewa` (`/occupancies`) berbasis RBAC permission, lengkap dengan `Batch Generator` (`POST /rooms/batch`), tab `Tipe Kamar`, galeri foto lokal (`POST /rooms/:id/images/upload` ke `uploads/rooms/` dengan `TODO(storage)` MinIO/S3), serta fitur `Edit Gedung` dan edit permission `Role Kustom`.
- Memperkaya respons API `occupancies` dengan `roomNumber`, `roomTypeName`, `residentName`, `residentEmail`.
- Verifikasi: Backend **11/11 suite (52/52 test)**, Frontend `flutter analyze` **0 issue** & **27/27 test** lulus + `flutter build web --release` sukses; daemon `:3001` & `:8081` aktif.
**Dokumen yang diupdate:**
- `Project/docs/00_overview/ARCHITECTURE.md`, `Project/docs/00_overview/STATE.md`, `Project/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Pemeriksaan manual oleh pengguna di `http://localhost:8081`, lalu lanjut Sprint 2 (`finance` + Midtrans) & migrasi Object Storage.
**Catatan/masalah:**
- `uploads/` lokal hanya untuk prototipe/dev dan di-gitignore; produksi direncanakan ke MinIO/S3.

---

## [2026-11-28 21:30] Adaptasi Desain & Interaksi KostFlow pada Flutter Web dan Tema Login Keycloak 26

**Status:** Selesai
**Dikerjakan:**
- Menerapkan sistem token & Light/Dark mode `KostFlow` (`kost_palette.dart`, `ui_preferences.dart`, `app_theme.dart`), shared components (`kost_logo.dart`, `kost_board_card.dart`, `kost_promo_card.dart`), serta `app_shell_scaffold.dart` dengan sidebar terkategori `256px ↔ 76px` dan header editorial.
- Merancang ulang seluruh halaman Sprint 1 (`login_page.dart`, `oidc_callback_page.dart`, `dashboard_home_page.dart` papan Kanban 3 kolom + modal detail kamar, `buildings_page.dart`, `rooms_page.dart`, `occupancies_page.dart`, `catalog_booking_page.dart`, `rbac_page.dart` Role Builder 2 kolom, `profile_page.dart`).
- Menambahkan tema login custom Keycloak 26 `kostflow` (`Project/infra/keycloak/themes/kostflow/`) di `docker-compose.yml` dan realm `kost-management`.
- Menambahkan `test/kostflow_interactions_test.dart`; `flutter analyze` 0 issue, `flutter test` **24/24 lulus**, build release sukses. 9 screenshot live direkam & diinspeksi sebelum browser diambil alih pengguna.
**Dokumen yang diupdate:**
- `Project/docs/00_overview/STATE.md`, `Project/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Lanjut ke **Sprint 2** (`finance` + Midtrans) setelah pengguna selesai meninjau browser.
**Catatan/masalah:**
- Menambahkan polish spasi `_UnitTile` dan lebar penuh kartu user RBAC lalu mem-build ulang `build/web`.

---

## [2026-11-28 18:52] Unit Test Lengkap Backend & Frontend, Uji Live E2E API, & QA UI Browser Sprint 1

**Status:** Selesai
**Dikerjakan:**
- Memperluas cakupan unit test backend menjadi **11 suite (49 test)** dan unit/widget test frontend menjadi **21 test**.
- Menjalankan stack live (`kost-postgres` `:5432`, `kost-keycloak` `:8080`, backend `:3001`, web `:8081`), menerapkan migrasi MikroORM #1–#2, dan memverifikasi 8 skenario E2E API (termasuk isolasi multi-tenant dan Skenario E tanpa Finance).
- Memperbaiki bug live (`tsconfig.build.json`, `BuildingService.updateSettings`, `usePathUrlStrategy()`, auth redirect guard di `main.dart`/`app_router.dart`/`app_shell_scaffold.dart`/`login_page.dart`, `DropdownButtonFormField.isExpanded`).
- Memverifikasi login SSO Keycloak PKCE, Building Switcher (`GDG-A` <-> `GDG-B`), dan seluruh 8 halaman UI Flutter Web secara langsung di browser tanpa console/HTTP error.
**Dokumen yang diupdate:**
- `Project/docs/00_overview/STATE.md`, `Project/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Lanjut ke Sprint 2: Modul `finance` (`invoices`, `payments`, `fines`, `expenses`, `refund_requests`, Two-Phase DP, Midtrans SNAP & webhook idempoten).
**Catatan/masalah:**
- Backend 11/11 suite (49/49 test) lulus; Frontend `flutter analyze` 0 issue & 21/21 test lulus.

---

## [2026-11-28 18:29] Sprint 1B — Implementasi Frontend Flutter Web 4 Modul Core, Building Switcher, & Dashboard F07

**Status:** Selesai
**Dikerjakan:**
- Menyelesaikan antarmuka Flutter Web Clean Architecture untuk 4 modul Core: `BuildingsPage` + 6 saklar modul, `RoomsPage`, `DashboardHomePage` (F07 KPI + denah kamar), `OccupanciesPage` (state machine ADR-016), `CatalogBookingPage` (portal pemesanan), `RbacPage` (Dynamic Role Builder + kelola staf), `ProfilePage`, serta **Building Switcher** di `AppShellScaffold`.
- Memperbarui GetIt DI, AutoRoute (9 route), dan widget test (`test/sprint1_widgets_test.dart`).
**Dokumen yang diupdate:**
- `Project/docs/00_overview/STATE.md`, `Project/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Uji coba live *end-to-end* Sprint 1 setelah OrbStack dinyalakan, lalu lanjut ke Sprint 2 (`finance` + Midtrans).
**Catatan/masalah:**
- `flutter analyze` 0 issue, `flutter test` 3/3 lulus, dan `flutter build web --release --no-web-resources-cdn` sukses.

---

## [2026-11-28 18:18] Sprint 1A — Implementasi Backend 4 Modul Core (`auth`, `building`, `room`, `lease`) & Dashboard F07

**Status:** Selesai
**Dikerjakan:**
- Menyelesaikan seluruh backend 4 modul Core (`auth`, `building`, `room`, `lease`) + `GET /occupancy-dashboard` (F07) + `Migration20261128000002_InitRoomLeaseAndPermissions.ts` (seed 29 permissions granular & role mapping bawaan).
- Menjaga enkapsulasi ketat: 0 cross-module entity import, 0 FK fisik lintas modul, komunikasi lewat `QueryGateway` ports dan `EventEmitter2`.
- Menambah unit test untuk `auth`, `building`, `room`, dan `lease` (termasuk uji Skenario E tanpa Finance, anti-bentrok pessimistic lock, dan validasi `min_rental_months`).
**Dokumen yang diupdate:**
- `Project/docs/00_overview/STATE.md`, `Project/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Sprint 1B: Frontend Flutter Web untuk 4 Modul Core + Building Switcher + Dashboard F07.
**Catatan/masalah:**
- Build, lint, dan 9/9 test suite (24/24 test) lulus.

---

## [2026-11-28 18:09] Sprint 0 Bagian C — Scaffolding Infra, Backend NestJS/MikroORM, & Frontend Flutter Web

**Status:** Selesai
**Dikerjakan:**
- Menyiapkan `Project/infra/` (`docker-compose.yml`, `init-databases.sql`, `realm-export.json`, `.env.example`).
- Menyiapkan `Project/backend/` (NestJS 11 + MikroORM 6 + PostgreSQL, `GatewayModule` 4 guard + `ModuleRegistry`, `AuthModule`, `BuildingModule`, 8 modul skeleton, migration awal M1+M2, `/api/v1/health`, `/api/v1/auth/me`, Swagger `/api/docs`, dan 5 unit test suite lulus).
- Menyiapkan `Project/frontend/` (Flutter Web `3.41.2` Clean Architecture, OIDC PKCE `OidcService`, `DioClient`, `AutoRoute`, `AuthBloc`, `LoginPage`, `OidcCallbackPage`, `DashboardHomePage`, `AppShellScaffold`, widget test lulus, `flutter analyze` 0 issue).
**Dokumen yang diupdate:**
- `Project/docs/00_overview/STATE.md`
- `Project/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
- `Docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Verifikasi live Docker Compose + migration + OIDC login setelah OrbStack dinyalakan.
- Lanjut ke Sprint 1 (4 modul Core + Dashboard).
**Catatan/masalah:**
- Docker daemon (OrbStack) sedang tidak aktif sehingga hanya sintaks `docker compose config` yang diverifikasi; runtime container dijalankan setelah daemon aktif.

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
