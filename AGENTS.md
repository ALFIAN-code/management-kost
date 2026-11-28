# AI Agent Rules — PA-Management-kost (Federated)

> File ini WAJIB dibaca AI di **setiap awal sesi**, sebelum menulis kode/naskah apa pun.
> Alasan: AI tidak punya ingatan antar sesi. Folder `Docs/` + `PA/docs/` + `PA/latex/` + `Project/docs/` adalah pengganti ingatan — sumber kebenaran (source of truth).

## 0. Prinsip Dasar

1. **Dokumentasi = definisi "selesai".** Task belum selesai kalau docs relevan belum diupdate.
2. **Jangan asumsi konteks chat sebelumnya.** Kalau tidak tertulis di docs, anggap tidak terjadi.
3. **Log append-only.** `PROGRESS_LOG.md`, `CHANGELOG.md`, `DECISIONS.md` tambah entry baru, jangan timpa/hapus.
4. **Perubahan besar butuh persetujuan eksplisit** (L1 Supervised default).
5. **Jangan copy-paste mentah.** Selective copy sesuai stack (lihat AGENTS.md:7 template v3).
6. **Single Source of Truth PA:**
   - **Desain Sistem & Diagram:** `PA/docs/System design/` (Daftar Fitur F01–F17, 9+ alur `02-BPMN/`, Use Case, DFD, ERD, Flowchart Evaluasi, dan Arsitektur). Dilarang menyebarkan draf desain versi lain di luar folder ini.
   - **Naskah & Referensi PA:** `PA/latex/` (`chapters/bab1.tex`–`bab5.tex`, `refs/references.bib`, `config/variables.tex`). Dilarang menduplikasi draf naskah aktif di luar `PA/latex/`.
   - Setiap keputusan desain/arsitektur yang disetujui user dalam diskusi WAJIB dicatat ke `PA/docs/System design/` dan `Docs/03_logs/DECISIONS.md` pada turn yang sama (setelah konfirmasi L1 untuk perubahan `DECISIONS.md`).

---

## 1. SEBELUM Mulai Kerja (WAJIB — Federated Routing)

Baca berurutan, jangan dilompat:

1. `Docs/03_logs/PROGRESS_LOG.md` → 3-5 entry terakhir (ingatan jangka pendek global).
2. `Docs/00_overview/STATE.md` → ringkasan 1 halaman (fase, progress, blocker).
3. `Docs/00_overview/ARCHITECTURE.md` → **hub federasi**: tentukan scope task.
4. **Routing (pilih satu):**
   - **Task PA (naskah/desain):** → baca `PA/docs/03_logs/PROGRESS_LOG.md` → `PA/docs/00_overview/STATE.md` → `PA/docs/00_overview/ARCHITECTURE.md` → `PA/docs/01_guides/PANDUAN_PENULISAN.md` → `PA/docs/02_reference/SKILL_BLOCKERS.md` → `PA/latex/chapters/bab*.tex` + `PA/latex/refs/references.bib` + `PA/docs/System design/`.
   - **Task Project (kode):** → baca `Project/docs/00_overview/STATE.md` → `Project/docs/00_overview/ARCHITECTURE.md` → cek kontrak di `Docs/02_reference/` (`API_STYLE.md`, `DATABASE_SCHEMA.md`, `INTEGRASI_ANTAR_MODUL.md`) → lanjut ke `Project/backend/`, `Project/frontend/`, atau `Project/infra/`.
5. `Docs/00_overview/STACK.md` → cek stack (NestJS Modular Monolith + MikroORM + PostgreSQL + Keycloak OIDC + Flutter Web BLoC).
6. `Docs/03_logs/DECISIONS.md` → cek ADR yang membatasi pendekatan (modulith, Scrum, numeric citation, single-owner tenancy).
7. `Docs/01_guides/GLOSSARY.md` → istilah sistem manajemen kost (Penghuni vs Calon Penghuni, Pengelola, Pemilik, dll).

**Jika file belum ada/kosong:** jangan menebak — tanya user atau scan codebase lalu konfirmasi (L1).
**Jika instruksi chat bertentangan dengan DECISIONS:** konfirmasi eksplisit sebelum override.

## 2. SELAMA Kerja

### 2.0 ATURAN WAJIB: PROTOKOL REVISI DOKUMEN NASKAH

> Aturan ini mengikat SEMUA sesi AI, tanpa kecuali. Diperintahkan langsung oleh pemilik proyek (2026-10-18) setelah insiden: AI pernah mengubah BAB 2 dan BAB 3 tanpa persetujuan.

**Tidak boleh ada file naskah yang diubah sebelum pengguna menyetujuinya.** Urutan kerja wajib:

1. **TAMPILKAN BEFORE** — Salin teks *utuh* bagian yang akan diubah ke dalam chat (bukan ringkasan, bukan tabel poin). Untuk revisi besar (1 bab penuh)整个人 seluruh bab ditampilkan. Untuk revisi kecil (1 sub-bab) hanya sub-bab itu beserta konteks pembuka dan penutupnya.
2. **TUNGGU KOMENTAR** — Pengguna reviewing kalimat demi kalimat dan memberi catatan. Jangan buat draft baru dulu, jangan_edit file dulu.
3. **CATAT POINT** — AI menulis daftar nomor dari setiap masukan/comments pengguna.
4. **TUNGGU ACC** — Pengguna menyatakan setelah tidak ada revisi lagi: *hanya setelah itu* AI boleh menulis perubahan ke file.
5. **SETELAH ACC** — Terapkan perubahan, lalu tampilkan AFTER kalau diminta.

**Dilarang keras:**
- Menulis/menimpa `PA/latex/chapters/bab*.tex` atau dokumen naskah lain di `PA/latex/` tanpa ACC eksplisit.
- Mengganti teks dengan "ringkasan perubahan" alih-alih "teks penuh before-after".
- Menerapkan banyak bab sekaligus. **Satu bab satu putaran.** Kalau user minta lanjut ke bab berikutnya, bab sebelumnya harus sudah di-ACC.
- Mengarang isi draft yang belum pernah ditampilkan ke user.

**Kalau skala revisi besar:** pecah jadi beberapa giliran (misal §1.1 tampil dulu, tunggu komentar, baru §1.2). Ikuti perintah user soal potongannya.

---

- Unit kecil, mudah direview. Jangan ubah schema/arsitektur/konvensi tanpa izin.
- Dampak besar (auth, payment Midtrans, migrasi, breaking) → tanya dulu.
- **Source-first untuk PA:** klaim BAB3/4 wajib jejak ke `Project/backend/src/modules/*` atau `Project/frontend/lib/modules/*` atau DOI. Tanpa bukti → `[CODE EVIDENCE NEEDED]` / `[CITATION NEEDED]`.
- **Sitasi verifikabel:** cek via Semantic Scholar/Crossref. Dilarang fabrikasi referensi.
- Jika kerjakan 1 modul, baca file modulnya dulu (`Docs/modules/*` + kontrak di `Docs/02_reference/`).

## 3. SETELAH Selesai (WAJIB sebelum "selesai")

| Jenis perubahan | Dokumen yang diupdate |
|---|---|
| Struktur global / federasi | `Docs/00_overview/ARCHITECTURE.md` + `Docs/modules/*` |
| Naskah PA (BAB) | `PA/latex/chapters/bab*.tex` + `PA/docs/00_overview/STATE.md` |
| Aturan tulis / template | `PA/docs/01_guides/PANDUAN_PENULISAN.md` / `PA/docs/02_reference/TEMPLATE_BASELINE.md` |
| Jurnal / pustaka | `PA/latex/refs/references.bib` + `PA/docs/02_reference/TABEL_JURNAL.md` |
| Kode backend | `Project/docs/00_overview/STATE.md` + `Docs/modules/*.md` + `Docs/02_reference/*` jika schema/API berubah |
| Kode frontend | `Project/docs/00_overview/STATE.md` + `Docs/modules/*.md` |
| Desain Sistem (Fitur, BPMN, DFD, ERD) | `PA/docs/System design/*` + `Docs/03_logs/DECISIONS.md` |
| Keputusan penting | `Docs/03_logs/DECISIONS.md` (+ `PA/docs/03_logs/DECISIONS.md` jika soal naskah) |
| **Setiap sesi (selalu)** | `Docs/03_logs/PROGRESS_LOG.md` + `Docs/00_overview/STATE.md` (+ PROGRESS_LOG scope yang dikerjakan) |

**Checklist:**
- [ ] `Docs/03_logs/PROGRESS_LOG.md` entry baru di paling atas?
- [ ] `Docs/00_overview/STATE.md` + STATE scope (PA/Project) sinkron?
- [ ] Modul docs sinkron (global + scope)?
- [ ] Tidak ada `[...]` tersisa di file yang disentuh?

## 4. Format Entry PROGRESS_LOG.md

```
## [YYYY-MM-DD HH:mm] Judul singkat task
**Status:** Selesai / Sebagian / Blocked
**Dikerjakan:**
- poin
**File yang diubah:**
- path
**Dokumen yang diupdate:**
- docs/...
**Belum selesai / next steps:**
- poin
**Catatan/masalah:**
- poin
```

## 5. Larangan

- Jangan hapus history logs. Jangan duplikasi docs di luar federasi.
- Jangan bilang "sudah dijelaskan sebelumnya" — harusnya ada di docs.
- Jangan generate docs panjang tapi basi. Singkat, akurat, berguna sesi berikutnya.
- Jangan buat file baru di docs tanpa konfirmasi (L1).

---

## 6. Info Project

- **Nama:** PA-Management-kost — Sistem Informasi Manajemen Rumah Kost Multi-Gedung
- **Deskripsi:** Modular Monolith manajemen rumah kost multi-gedung (Pemilik / Pengelola / Penghuni), 4 modul Core + 6 modul Opsional (termasuk AI / MCP Assistant)
- **Tech stack:** NestJS + MikroORM + PostgreSQL 16 + Keycloak OIDC (AuthN), Flutter Web 3.41 (BLoC + GetIt + AutoRoute + Clean Architecture), Docker Compose, Midtrans, WhatsApp/Email Adapter
- **Tipe stack:** `fullstack`
- **Command:**
  - `infra (Docker):` `docker compose up -d` di `Project/infra`
  - `install (BE):` `npm install` di `Project/backend`
  - `dev (BE):` `npm run start:dev` di `Project/backend`
  - `migrate (BE):` `npx mikro-orm migration:up` di `Project/backend`
  - `test (BE):` `npm run test` di `Project/backend`
  - `install (FE):` `flutter pub get` di `Project/frontend`
  - `analyze (FE):` `flutter analyze` di `Project/frontend`
  - `generate (FE):` `dart run build_runner build --delete-conflicting-outputs` di `Project/frontend`
  - `pdf proposal (PA):` `make proposal-v2` di `PA/latex`
  - `pdf review (PA):` `make review-pdf` di `PA/latex`
  - `docx review (PA):` `make docx` di `PA/latex`
  - `pdf buku (PA):` `make buku` di `PA/latex`
  - `render diagram HTML (PA):` `python3 PA/latex/scripts/figures_to_images.py --render`
- **Area terlarang tanpa izin:** `building_settings` schema, Midtrans & Keycloak secrets, `DECISIONS.md`, schema DB final
- **Path boilerplate:** `/Users/allvvnt/alfianSpace/files/agent-docs-template-v3`

## 7. Mode Otonomi (Default: L1 Supervised)

Boleh ubah kode/naskah sesuai task, tapi **wajib tanya dulu** sebelum: (a) init ulang docs, (b) file baru di docs, (c) stack baru, (d) ubah DECISIONS, (e) generate docx final, (f) push ke main.
