# Progress Log — PA (Bimbingan & Revisi)

> Append-only. Entry baru di paling atas. Sinkron ringkas ke `Docs/03_logs/PROGRESS_LOG.md`.

---

## [2026-11-28 17:12] Pembersihan Artefak Draft & Sinkronisasi `PA/docs/System design/` Pra-Development
**Status:** Selesai
**Dikerjakan:**
- Mengarsipkan seluruh draft lama, mockup belum terpakai (`07-Mockup-UI/`), `erd_13_tabel.*`, `DAFTAR_KEBUTUHAN_DIAGRAM.md`, `gambar_2_13_piramida_pengujian.*`, `erd_fix_2.drawio.png`, serta file `.mmd` BPMN ke `PA/old-files/archive-system-design-drafts/`.
- Mengubah label database `arsitektur_backend_modulith.html` menjadi `21 tabel domain`, merender ulang PNG, lalu menyalinnya ke `bab2_03_arsitektur_modulith.png` dan `bab3_03_arsitektur_backend.png`.
- Memperbarui `PA/docs/System design/README.md` dan `06-Teori-Penunjang/README.md` agar siap dipakai sebagai acuan tunggal fase *development*.
**File yang diubah:**
- `PA/docs/System design/01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.{html,svg,png}`
- `PA/latex/assets/diagrams/{bab2_03_arsitektur_modulith.png,bab3_03_arsitektur_backend.png}`
- `PA/docs/System design/README.md`, `PA/docs/System design/06-Teori-Penunjang/README.md`

---

## [2026-11-28 17:05] Konsolidasi Single Source of Truth PA (`PA/latex/` + `PA/docs/System design/`)
**Status:** Selesai
**Dikerjakan:**
- Memindahkan `figures_to_images.py` ke `PA/latex/scripts/figures_to_images.py` dan mengarsipkan `PA/docs/modules/` ke `PA/old-files/archive-markdown-modules/` agar tidak terjadi dualitas dengan `PA/latex/`.
- Memperbarui `AGENTS.md`, `Docs/00_overview/ARCHITECTURE.md`, `Docs/modules/*.md`, `PA/docs/00_overview/ARCHITECTURE.md`, `PA/docs/01_guides/PANDUAN_PENULISAN.md`, `PA/docs/02_reference/TEMPLATE_BASELINE.md`, `PA/docs/02_reference/DAFTAR_PUSTAKA.md`, dan `PA/docs/System design/DAFTAR_FITUR.md` agar seluruh panduan AI menunjuk ke `PA/latex/` (SoT naskah) dan `PA/docs/System design/` (SoT desain & diagram, 10 modul + `02-BPMN/`).
**File yang diubah:**
- `PA/latex/scripts/figures_to_images.py`, `AGENTS.md`, `Docs/00_overview/ARCHITECTURE.md`, `Docs/modules/*.md`, `PA/docs/00_overview/ARCHITECTURE.md`, `PA/docs/01_guides/PANDUAN_PENULISAN.md`, `PA/docs/02_reference/TEMPLATE_BASELINE.md`, `PA/docs/02_reference/DAFTAR_PUSTAKA.md`, `PA/docs/System design/DAFTAR_FITUR.md`
**Belum selesai / next steps:**
- Melengkapi BAB 4–5 dan prelim di `PA/latex/` pada fase Buku PA.

---

## [2026-11-22 22:20] Revisi Pasca-Sidang Penguji (BAB 1–3, Modul AI ke-10, Evaluasi, & 2 Diagram Baru)
**Status:** Selesai (seluruh revisi BAB 1–3 & 28 diagram di `PA/latex/` terverifikasi)
**Dikerjakan:**
- **BAB 1 (`bab1.tex`, `bab1/README.md`):** Menyederhanakan Permasalahan & Tujuan ke **5 poin sinkron 1-ke-1**, memperjelas perbandingan 4 proyek lama (34 tabel domain) vs 10 modul baru (4 Core + 6 Opsional termasuk `AI / MCP Assistant`), memperbarui Batasan Masalah (10 modul), dan mengubah *bullets* Manfaat menjadi *numbering*.
- **BAB 2 (`bab2.tex`, `bab2/README.md`):** Membuat diagram ERD sistem lama baru `08-design-lama/erd_sistem_lama.{html,svg,png}` berformat standar `erd_sistem_dinamis.png` (34 tabel domain & RBAC aktual), menyalin ke `bab2_02_erd_lama.png`, menambah `Tabel 2.2 Perbandingan Sistem Lama vs Baru`, dan mengubah seluruh `itemize` menjadi `enumerate`.
- **BAB 3 (`bab3.tex`):** Menata ulang menjadi 7 sub-bab (`3.1 Rancangan Penelitian Scrum 4 Sprint` s.d. `3.7 Timeline Pengerjaan`), meresmikan `O6 · AI / MCP Assistant` sebagai modul ke-10, membuat `07-Evaluasi/flowchart_evaluasi.{html,svg,png}` (`bab3_18_flowchart_evaluasi.png`), melengkapi rancangan evaluasi 5 aspek tanpa UAT/SUS (`Tabel 3.5` & `Tabel 3.6` Skenario A–E), serta mengubah seluruh 19 blok `itemize` menjadi `enumerate`.
- **Verifikasi:** Skrip Python `PA/latex/` lulus 100% (0 `itemize`, 28/28 diagram PNG terpakai, 69 `\ref` cocok, 25 `\cite` cocok di `references.bib`).
**File yang diubah/dibuat:**
- `PA/latex/chapters/bab1.tex`, `bab2.tex`, `bab3.tex`
- `PA/docs/modules/bab1/README.md`, `bab2/README.md`, `figures_to_images.py`
- `PA/docs/System design/08-design-lama/erd_sistem_lama.{html,svg,png}`, `PA/docs/System design/07-Evaluasi/flowchart_evaluasi.{html,svg,png}`
- `PA/latex/assets/diagrams/bab2_02_erd_lama.png`, `bab3_18_flowchart_evaluasi.png`
**Belum selesai / next steps:**
- Compile PDF di `PA/latex/` via MacTeX lokal (`brew install --cask mactex-no-gui`) atau Overleaf.

---

## [2026-11-22 21:15] Restrukturisasi Naskah BAB 1–2 & Setup LaTeX (`PA/latex/`) sebagai Source of Truth Baru
**Status:** Sebagian (naskah & proyek LaTeX siap terverifikasi; kompilasi PDF menunggu instalasi MacTeX atau Overleaf)
**Dikerjakan:**
- Merestrukturisasi `PA/docs/modules/bab1/README.md` (ringkas §1.1 tanpa `1.1.1`/`1.1.2`, `1.3 Batasan Masalah` sebelum `1.4 Tujuan`, `1.5 Manfaat` 2 kelompok, sitasi awal `[1]`) dan `bab2/README.md` (memindahkan `Tabel 2.1` sistem lama & 8 temuan ke `2.1.1`, `2.1.2 Evolusi Desain Sistem`, penomoran `Gambar 2.1`–`2.10` + `Tabel 2.2` Penelitian Terkait, `2.3.1 Sintesis`), lalu menyelaraskan rujukan di `bab3/README.md` dan membangun ulang `full_draft.md` (27 gambar ter-embed).
- Melakukan setup template resmi PENS `jhiven/buku-pa-pens-latex` di `PA/latex/` sebagai **Source of Truth** baru:
  - Konfigurasi identitas & paket `listings` (`config/variables.tex`, `config/packages.tex`).
  - Menghapus 4 gambar contoh template dan menyalin seluruh 27 diagram `.png` dari `PA/docs/System design/` ke `PA/latex/assets/diagrams/`.
  - Menyusun `PA/latex/refs/references.bib` (28 entri IEEE `IEEEtranN.bst`), mengonversi penuh `chapters/bab1.tex`–`bab3.tex`, dan menyiapkan kerangka bersih `bab4.tex`–`bab5.tex`.
  - Verifikasi skrip Python: brace & env seimbang, 27 gambar valid & terpakai, seluruh `\cite`/`\ref` cocok, urutan sitasi Bab 1 dimulai dari `[1]`, 0 string sisa template.
**File yang diubah/dibuat:**
- `PA/docs/modules/bab1/README.md`, `bab2/README.md`, `bab3/README.md`, `full_draft.md`
- `PA/latex/` (`config/variables.tex`, `config/packages.tex`, `refs/references.bib`, `chapters/bab1.tex`–`bab5.tex`, `assets/diagrams/`)
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
- `PA/docs/00_overview/STATE.md`
- `PA/docs/00_overview/ARCHITECTURE.md`
**Belum selesai / next steps:**
- Kompilasi PDF (`make proposal-v2` / `make progres-v2` / `make buku`) setelah instalasi `mactex-no-gui` lokal atau via Overleaf.
- Mengisi `pages/abstrak.tex`, `pages/abstract.tex`, `pages/kata_pengantar.tex`, `pages/biodata.tex`, nama Penguji 1–2 di `config/variables.tex`, dan isi Bab 4–5 saat fase Buku PA.
**Catatan/masalah:**
- `pdflatex`, `latexmk`, `bibtex`, dan `gs` belum terinstal di mesin lokal sehingga build PDF belum dapat dieksekusi di sesi ini.

---

## [2026-11-22 19:17] Sinkronisasi Naskah Markdown BAB 1–3 & Daftar Pustaka dengan PDF Master (`Naskah Proyek Akhir 1.0.pdf`)
**Status:** Selesai
**Dikerjakan:**
- Menyinkronkan `PA/docs/modules/bab1/README.md`, `bab2/README.md`, `bab3/README.md`, dan `referensi/DAFTAR_PUSTAKA_LENGKAP.md` terhadap `PA/master/Naskah Proyek Akhir 1.0.pdf` sebelum migrasi ke template LaTeX `jhiven/buku-pa-pens-latex`.
- Memperbaiki seluruh tautan gambar: `Gambar 2.3` (`c4_level3_flutter_clean_architecture.png`), `Gambar 3.1`–`3.3` (`.png`), `Gambar 3.4`–`3.12` (9 diagram BPMN `.png`), dan `Gambar 3.19` (`diagram_klasifikasi_modul.png`).
- Membersihkan artefak PDF Master (duplikasi baris 1–5 di `Tabel 2.1`, teks nyasar `"Naskah Proyek Akhir 1.0"` di §2.2.12, serta typo di BAB 2 & Daftar Pustaka `[5]`–`[8]`).
- Memperbarui `figures_to_images.py` (`erd_sistem_dinamis.html`, `diagram_klasifikasi_modul.html`, proteksi `.png` BPMN dari overwrite `.mmd`) dan meregenerasi `full_draft.md` dengan seluruh 27 gambar ter-embed.
**File yang diubah:**
- `PA/docs/modules/bab1/README.md`
- `PA/docs/modules/bab2/README.md`
- `PA/docs/modules/bab3/README.md`
- `PA/docs/modules/referensi/DAFTAR_PUSTAKA_LENGKAP.md`
- `PA/docs/modules/figures_to_images.py`
- `PA/docs/modules/full_draft.md`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
- `PA/docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Setup template LaTeX (`jhiven/buku-pa-pens-latex`) dan konversi naskah BAB 1–3 + BibTeX + 27 aset gambar.

---

## [2026-10-29 09:50] Ratifikasi Final Skema 21 Tabel Domain dan Sinkronisasi Naskah Bab 1–3
**Status:** Selesai
**Dikerjakan:**
- Menetapkan skema 21 tabel domain utama (24 entitas fisik) dari `PA/docs/System design/04-ERD/erd_sistem_dinamis.html` sebagai Single Source of Truth rancangan basis data sistem.
- Memperbarui ADR-014 di `Docs/03_logs/DECISIONS.md` dan menambahkan `PA-DEC-004` di `PA/docs/03_logs/DECISIONS.md`.
- Memperbarui naskah lokal `PA/docs/modules/bab3/README.md`:
  1. §3.6 dan §3.6.1 diselaraskan ke skema 21 tabel domain.
  2. Gambar 3.18 dikaitkan ke `PA/docs/System design/04-ERD/erd_sistem_dinamis.png`.
  3. Menjabarkan rincian 21 tabel domain pada 9 modul (M1–M4 Core, O1–O5 Opsional) secara utuh.
- Menyelaraskan seluruh referensi "18–19 tabel" menjadi "skema 21 tabel domain" di `bab1/README.md`, `bab2/README.md`, `bab3/DESAIN_REWRITE_FASE1.md`, dan `full_draft.md`.
**File yang diubah:**
- `PA/docs/modules/bab3/README.md`
- `PA/docs/modules/bab1/README.md`
- `PA/docs/modules/bab2/README.md`
- `PA/docs/modules/full_draft.md`
- `PA/docs/modules/bab3/DESAIN_REWRITE_FASE1.md`
- `Docs/03_logs/DECISIONS.md`
- `PA/docs/03_logs/DECISIONS.md`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
- `PA/docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Pengguna menerapkan prompt koreksi pada Google Doc/PDF untuk deskripsi 21 tabel dan pembersihan sisa teks.
- Melanjutkan perancangan visual Mockup Antarmuka Web (§3.7) untuk 3 role.

---

## [2026-10-29 07:35] Penyelarasan Redaksi Naskah BAB 3 dengan Diagram Lego Klasifikasi Modul
**Status:** Selesai
**Dikerjakan:**
- Menyelaraskan teks naskah pada `PA/docs/modules/bab3/README.md` (§3.6.3 dan §3.6.4):
  1. Menambahkan kolom *Nama Fungsi Awam* di Tabel 3.6.3 agar sejalan dengan label pada balok diagram Lego.
  2. Menyisipkan 4 poin penjelasan naratif analogi susunan balok Lego di bawah Gambar 3.19: Module Gateway sebagai baseplate ungu, Modul Inti sebagai balok biru pondasi tetap, Modul Tambahan sebagai balok hijau plug & play, serta balok Keuangan terangkat sebagai bukti independensi saat fitur dimatikan.
  3. Menyeragamkan istilah label modul tambahan di Tabel 3.6.4 pengujian (Keuangan & Tagihan, Perawatan, Inventaris, Buku Tamu, Notifikasi).
**File yang diubah:**
- `PA/docs/modules/bab3/README.md`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Tahap berikutnya: Melanjutkan perancangan visual Mockup Antarmuka Web (§3.7) untuk 3 role.

## [2026-10-29 07:20] Redesain Diagram Klasifikasi Modul: Ilustrasi Lego
**Status:** Selesai (tampilan akhir belum dicek mata oleh AI, mohon dicek pengguna)
**Dikerjakan:**
- Mengganti isi `04-ERD/diagram_klasifikasi_modul.{html,svg,png}` dengan ilustrasi gaya Lego: alas ungu *Module Gateway*, 5 brick hijau modul tambahan di atas alas (satu terangkat, berlabel "Dilepas: sistem tetap berjalan"), 5 brick biru modul inti di bawah alas.
- Tanpa kartu, bullet, kode fitur, atau istilah teknis. Gambar 3.19 di BAB 3 tidak berubah (file PNG sama).
**File yang diubah:**
- `PA/docs/System design/04-ERD/diagram_klasifikasi_modul.{html,svg,png}`
**Belum selesai / next steps:**
- Pengguna cek tampilan; revisi warna/label bila perlu.

## [2026-10-29 07:05] Redesain Diagram Klasifikasi Modul Menjadi SVG Vektor & Ekspor PNG 2x
**Status:** Selesai
**Dikerjakan:**
- Merekonstruksi `PA/docs/System design/04-ERD/diagram_klasifikasi_modul.html` menjadi diagram vektor SVG utuh dengan tata letak visual modern standar publikasi:
  1. Header bar profesional dengan tombol ekspor SVG & PNG (2x resolusi cetak).
  2. Modul Tambahan (Opsional) berdesain hijau emerald dengan saklar virtual (ON / OFF) per gedung.
  3. Jalur penghubung fleksibel (Loose Coupling Bus) dengan panah putus-putus dua arah, menegaskan nol keterikatan kaku (nol FK fisik).
  4. Modul Inti (Core) berdesain biru kokoh sebagai pondasi wajib selalu aktif di seluruh gedung.
  5. Kotak perbandingan dunia nyata: Kost Komersial (Semua Fitur ON) vs Asrama/Mes Gratis (Keuangan OFF, tanpa error database).
  6. Mengeliminasi seluruh istilah teknis/kode fitur (F01, dsb.) dan menggunakan bahasa alami yang mudah dipahami orang awam.
- Merender otomatis `diagram_klasifikasi_modul.svg` dan `diagram_klasifikasi_modul.png` (resolusi 2240x1710 px, 200 KB) menggunakan headless Edge.
- Memperbarui penomoran gambar di `PA/docs/modules/bab3/README.md`: `Gambar 3.19` disematkan untuk Diagram Klasifikasi Modul, dan nomor mockup diselaraskan menjadi `Gambar 3.20`, `3.21`, dan `3.22` berurutan tanpa jeda.
- Menambahkan indeks diagram di `PA/docs/System design/README.md`.
**File yang diubah:**
- `PA/docs/System design/04-ERD/diagram_klasifikasi_modul.html` (rekonstruksi SVG)
- `PA/docs/System design/04-ERD/diagram_klasifikasi_modul.svg` (baru)
- `PA/docs/System design/04-ERD/diagram_klasifikasi_modul.png` (baru)
- `PA/docs/modules/bab3/README.md`
- `PA/docs/System design/README.md`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Tahap berikutnya: Melanjutkan perancangan visual Mockup Antarmuka Web (§3.7) untuk 3 role dalam format komponen modern.

---

## [2026-10-23 03:33] Pembuatan Diagram BPMN 2.0 Alur 10: Pemesanan DP (Two-Phase Invoicing) & Refund Semi-Manual
**Status:** Selesai
**Dikerjakan:**
- Membuat diagram BPMN 2.0 resmi untuk alur kerja teknis engineering di `PA/docs/System design/02-BPMN/10_pembatalan_sewa_dan_refund/`:
  1. `alur_pembatalan_dan_refund.html`: Berkas interaktif berbasis SVG dengan tombol unduh SVG & PNG.
  2. `alur_pembatalan_dan_refund.svg`: Berkas vektor resolusi tinggi.
  3. `alur_pembatalan_dan_refund.png`: Berkas raster resolusi tinggi (1340x730 px).
  4. `README.md`: Spesifikasi alur, kamus data transisi status (*State Machine*), dan detail teknis scheduler/m-banking.
- Memodelkan 4 swimlane (Penghuni, Sistem Kost NestJS, Payment Gateway Midtrans, Pengelola Properti).
- Mengintegrasikan logika booking DP via Midtrans SNAP, penguncian status `Reserved`, cron job H-3 pelunasan, permohonan refund digital, transfer bank m-banking manual oleh pengelola, pengunggahan struk bukti transfer resmi, hingga pelepasan unit kamar kembali menjadi `available`.
- Memperbarui indeks BPMN di `PA/docs/System design/02-BPMN/README.md` dan `PA/docs/System design/README.md`.
**File yang diubah:**
- `PA/docs/System design/02-BPMN/10_pembatalan_sewa_dan_refund/*`
- `PA/docs/System design/02-BPMN/README.md`
- `PA/docs/System design/README.md`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Tahap berikutnya: Melanjutkan perancangan visual Mockup Antarmuka Web (§3.7) untuk 3 role dalam format komponen modern (shadcn/ui style).

---

## [2026-10-23 03:15] Sinkronisasi Total Naskah BAB 1–3 dengan PDF dan Integrasi Aturan DP & Refund
**Status:** Selesai (ACC Diterapkan)
**Dikerjakan:**
- Menyinkronkan seluruh naskah `bab1`, `bab2`, dan `bab3` di `PA/docs/modules/` dengan draf PDF terkini:
  1. **BAB 1:** Menyelaraskan judul resmi (*Arsitektur Modular Monolithic Berbasis Event-Driven untuk Sistem Informasi Manajemen Rumah Kost Terintegrasi.*), judul subbab 1.1.2, serta memperbarui batasan masalah §1.4 butir 2 mencakup pemesanan DP *Two-Phase Invoicing* dan *refund* semi-manual.
  2. **BAB 2:** Menata urutan diagram teori penunjang menjadi berurutan (Gambar 2.1 s.d. 2.9), membuat dan menautkan aset BLoC (`gambar_2_4_bloc_flow.png`), menautkan 6 diagram teori baru di `06-Teori-Penunjang/`, serta mengeliminasi sitasi blocker `[36]` dan `[41]`.
  3. **BAB 3:** Menghapus subbab Activity Diagram yang redundan, menata penomoran subbab (3.6 Rancangan Basis Data, 3.7 Rancangan Antarmuka), memperbarui tautan diagram DFD, Use Case (UML 2.5), dan ERD, serta menyisipkan detail logika bisnis DP & Refund pada §3.1, Tabel 3.1, §3.3.1, §3.3.2, dan aturan integritas data §3.6.2 butir 10.
**File yang diubah:**
- `PA/docs/modules/bab1/README.md`
- `PA/docs/modules/bab2/README.md`
- `PA/docs/modules/bab3/README.md`
- `PA/docs/System design/06-Teori-Penunjang/gambar_2_4_bloc_flow.{html,svg,png}`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Melanjutkan ke tahap perancangan visual Mockup Antarmuka Web (§3.7) untuk 3 role (Pemilik, Pengelola, Penghuni) dengan gaya komponen modern (shadcn/ui style).

---

## [2026-10-23 02:35] Ratifikasi ADR-013: Kebijakan Booking DP Dinamis (Two-Phase Invoicing), Alur Refund Semi-Manual, dan Penagihan Anniversary Cycle
**Status:** Selesai
**Dikerjakan:**
- Meratifikasi ADR-013 di `Docs/03_logs/DECISIONS.md` untuk memfasilitasi kebutuhan bisnis riil manajemen kost general multi-gedung tanpa menambah tabel cicilan baru:
  1. Kebijakan DP dinamis per gedung via `building_settings` (`booking_fee_mode`: `FULL_MONTH`, `FIXED_DP`, `NO_DP`).
  2. Pendekatan *Two-Phase Invoicing* (Invoice DP + Invoice Pelunasan H-3 masuk, tanpa tabel cicilan; tabel `invoices` cukup ditambah enum `type`).
  3. Alur pengembalian dana (*Refund*) semi-manual: pengajuan digital calon penghuni $\rightarrow$ verifikasi admin di menu *Refund Requests* $\rightarrow$ transfer m-banking manual $\rightarrow$ unggah bukti struk transfer $\rightarrow$ pelepasan unit kamar otomatis menjadi *available*.
  4. Siklus penagihan *Anniversary Date* (sesuai tanggal mulai huni) terbit H-7 otomatis, notifikasi dua arah (penghuni & admin), serta tombol aksi "Kirim Pengingat" (*Manual Reminder Trigger*) pada antarmuka tagihan pengelola.
- Memperbarui spesifikasi fitur F04, F08, F09, dan F16 di `PA/docs/System design/DAFTAR_FITUR.md`.
- Memperbarui `Docs/00_overview/STATE.md` menyelaraskan status arsitektur terbaru.
**File yang diubah:**
- `Docs/03_logs/DECISIONS.md`
- `PA/docs/System design/DAFTAR_FITUR.md`
- `Docs/00_overview/STATE.md`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Melanjutkan penyusunan draf Mockup Antarmuka Web (§3.8) untuk 3 role dalam format komponen modern (shadcn/ui style).

---

## [2026-10-23 01:16] Pembuatan 6 Diagram Teori Penunjang BAB 2 (Format HTML, SVG, PNG 2x)
**Status:** Selesai (Draf Siap Review)
**Dikerjakan:**
- Membuat 6 diagram teori penunjang BAB 2 yang dirancang ringkas, konseptual, dan minim whitespace di `PA/docs/System design/06-Teori-Penunjang/`:
  1. `gambar_2_3_nestjs_modul_di`: Pemisahan Modul & Dependency Injection pada NestJS (§2.2.3).
  2. `gambar_2_8_row_level_scoping`: Isolasi Data Antar Gedung pada Row-Level Scoping (§2.2.8).
  3. `gambar_2_9_oidc_jwks`: Alur Verifikasi Token OIDC dengan JWKS (§2.2.9).
  4. `gambar_2_11_midtrans_webhook`: Alur Pembayaran SNAP & Verifikasi Webhook (§2.2.11).
  5. `gambar_2_13_piramida_pengujian`: Piramida Pengujian beserta Komposisinya (§2.2.13).
  6. `gambar_2_14_mcp`: Alur Konsultasi AI via Model Context Protocol (§2.2.14).
- Setiap diagram dilengkapi file interaktif HTML dengan tombol unduh SVG dan PNG (2x resolusi cetak), serta aset vektor .svg dan raster .png siap pakai.
- Menyusun dokumentasi spesifikasi dan kamus di `PA/docs/System design/06-Teori-Penunjang/README.md`.
- Memperbarui daftar pustaka indeks di `PA/docs/System design/README.md`.
**File yang diubah:**
- `PA/docs/System design/06-Teori-Penunjang/*`
- `PA/docs/System design/README.md`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Menunggu tanggapan/ACC pengguna untuk diagram teori penunjang sebelum disisipkan ke naskah `PA/docs/modules/bab2/README.md`.

---

## [2026-10-23 10:45] Pembuatan UML 2.5 Use Case Diagram Global dalam Format HTML, SVG, dan PNG 2x

**Status:** Selesai
**Dikerjakan:**
- Merancang dan mengimplementasikan diagram Use Case global terpadu berbasis standar UML 2.5 di `PA/docs/System design/05-Use-Case/use_case_global.html`.
- Memodelkan batas sistem tunggal (*System Boundary*), 4 aktor primer (Pemilik, Pengelola, Penghuni, Teknisi), 4 aktor sistem eksternal (Keycloak OIDC, Mesin AI MCP, Midtrans Payment Gateway, WhatsApp Gateway), serta relasi `<<include>>` dan `<<extend>>`.
- Mengoptimasi tata letak menjadi super kompak (780x690 px, reduksi celah horizontal antar-kolom dari 180 px menjadi 35 px) dan bebas whitespace horizontal tanpa mengurangi satu pun use case maupun relasi.
- Memperbaiki handler ekspor PNG di browser yang sebelumnya terhambat oleh sintaks komentar XML ganda, serta menghitung ulang titik singgung garis dan panah secara geometris presisi pada perimeter elips.
- Membangun file visualisasi resolusi cetak: `use_case_global.svg` (780x690) dan `use_case_global.png` (1560x1380 px resolusi 2x).
- Mendokumentasikan spesifikasi fungsional use case dan relasi di `PA/docs/System design/05-Use-Case/README.md`.
**File yang diubah:**
- `PA/docs/System design/05-Use-Case/use_case_global.html`
- `PA/docs/System design/05-Use-Case/use_case_global.svg`
- `PA/docs/System design/05-Use-Case/use_case_global.png`
- `PA/docs/System design/05-Use-Case/README.md`
- `PA/docs/System design/README.md`
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Menampilkan BEFORE bagian naskah Bab 3 §3.4 untuk mendapat ACC pengguna sebelum menautkan aset diagram ke Gambar 3.13.

---

## [2026-10-23 09:30] Perbaikan Total Routing Panah, Titik Sambung, dan Resolusi Overlap pada 6 Diagram BPMN 2.0

**Status:** Selesai
**Dikerjakan:**
- Merevisi total routing garis dan susunan node visual pada 6 diagram alur BPMN 2.0 berdasarkan catatan review pengguna:
  1. `01_alokasi_penempatan_hunian`: Eliminasi overlap panah komersial ke tagihan dan perataan teks label.
  2. `02_penagihan_pembayaran`: Pemisahan koridor vertikal digital vs tunai serta penyesuaian titik tembus panah denda tepat ke bawah kotak tagihan.
  3. `03_laporan_kerusakan_fasilitas`: Penghapusan loop balik panah; seluruh panah ke bawah keluar dari sisi bawah kotak; penataan alur murni sekuensial kiri-ke-kanan.
  4. `04_pemeliharaan_rutin_berkala`: Pemisahan panah serah nota dan verifikasi pengelola; penggabungan cabang ke satu titik akhir (End Event) tunggal yang jelas.
  5. `06_pengawasan_buku_tamu`: Pemisahan kolom registrasi dan kedatangan tamu sehingga panah form rencana penghuni tidak memotong kotak tamu; penunggalan titik akhir.
  6. `08_pendataan_inventaris_aset`: Pemisahan jalur audit bersih dan denda kerusakan; penempatan kotak denda di luar jalur riwayat audit sehingga panah ke penghuni tidak menabrak kotak sistem.
- Mengekspor ulang SVG dan PNG 2x resolusi tinggi ke seluruh direktori terkait.
**File yang diubah:**
- 6 pasang berkas `.html`, `.svg`, dan `.png` di modul BPMN 01, 02, 03, 04, 06, dan 08.
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Tunggu konfirmasi akhir user mengenai visualisasi diagram BPMN.

---

## [2026-10-22 19:15] Konversi Seluruh Alur BPMN ke Format HTML Interaktif, SVG, dan PNG 2x Resolusi Tinggi

**Status:** Selesai
**Dikerjakan:**
- Mengonversi seluruh 9 diagram alur proses bisnis di `PA/docs/System design/02-BPMN` menjadi diagram kolaborasi BPMN 2.0 berbasis HTML/SVG dengan layout swimlane rapi, tipografi tebal dan tajam, serta bebas whitespace berlebih.
- Mengeliminasi nama endpoint teknis prematur/kaku agar representasi murni berorientasi proses bisnis dan mudah dibaca pada naskah dokumen Word/A4.
- Merender ulang seluruh berkas SVG dan PNG (2x scale) untuk 9 alur:
  1. Alur 01: Alokasi & Penempatan Hunian
  2. Alur 02: Penagihan & Pembayaran Sewa
  3. Alur 03: Pelaporan Kerusakan Fasilitas
  4. Alur 04: Pemeliharaan Rutin Berkala
  5. Alur 05: Pencatatan Pengeluaran Operasional
  6. Alur 06: Pengawasan Buku Tamu
  7. Alur 07: Pengaturan Hak Akses Dinamis (RBAC)
  8. Alur 08: Pendataan & Audit Inventaris Aset
  9. Alur 09: Konsultasi Asisten AI & Konteks Data
- Memperbarui katalog `PA/docs/System design/02-BPMN/README.md`.
**File yang diubah:**
- Seluruh berkas `.html`, `.svg`, dan `.png` pada 9 subdirektori `PA/docs/System design/02-BPMN/`.
- `PA/docs/System design/02-BPMN/README.md`
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Review pengguna untuk hasil diagram BPMN 2.0.

---

## [2026-10-22 18:30] Peningkatan Tipografi & Resolusi Seluruh Diagram Sistem (Siap Cetak Word/A4 16cm)

**Status:** Selesai
**Dikerjakan:**
- Memperbesar ukuran font dan menebalkan tipografi seluruh diagram arsitektur, DFD, dan ERD di `PA/docs/System design` agar terbaca tajam saat disematkan pada dokumen Word/A4 (~16 cm lebar cetak):
  1. `01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.html`: font judul diperbesar (23px bold, sub 18px), kanvas disesuaikan ke 1420x1460, ekspor SVG dan PNG resolusi tinggi (2840x2920) diperbarui.
  2. `01-Gambaran-umum/01_arsitektur_keseluruhan/arsitektur_terpadu.html`: font komponen utama diperbesar (18–22px, weight 700–800), label relasi diperbesar (15px), legenda dilebarkan dan diselaraskan, ekspor SVG dan PNG (2800x3060) diperbarui.
  3. `03-DFD/dfd_level_0_context.html`: font proses sentral diperbesar (28px/15px/13.5px), entitas (17px bold), label aliran data (12.5px bold), posisi label diperbaiki dari tabrakan garis, ekspor SVG dan PNG (2400x2000) diperbarui.
  4. `03-DFD/dfd_level_1_dekomposisi.html`: lebar kanvas diperbesar ke 1420px, font proses (17px/15px/13px), data store (15px/13.5px), entitas luar (15px/13px), label panah dipertebal (12.5–13px bold) dengan background pill anti-tumpang tindih, ekspor SVG dan PNG (2840x6054) diperbarui.
  5. `04-ERD/erd_13_tabel.html`: lebar kanvas 1420px, lebar tabel diperluas ke 190px (RH: 22px, HH: 28px), font kolom diperbesar (12px bold, tag key/tipe 10.5px bold), ekspor SVG dan PNG (2840x2054) diperbarui.
  6. `04-ERD/erd_sistem_dinamis.html`: diselaraskan dengan skala lebar kanvas 1420px (TW: 190px, RH: 22px), font diperbesar (12px bold monospace, header 14px bold), ekspor SVG dan PNG (2840x2670) diperbarui.
- Memperbaiki helper renderer Chrome headless (`render_diagram.py`) agar mendukung protokol `file://` lokal dan pemilihan elemen SVG terbesar secara otomatis.
**File yang diubah:**
- `PA/docs/System design/01-Gambaran-umum/01_arsitektur_keseluruhan/arsitektur_terpadu.html` + `.svg` + `.png`
- `PA/docs/System design/01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.html` + `.svg` + `.png`
- `PA/docs/System design/03-DFD/dfd_level_0_context.html` + `.svg` + `.png`
- `PA/docs/System design/03-DFD/dfd_level_1_dekomposisi.html` + `.svg` + `.png`
- `PA/docs/System design/04-ERD/erd_13_tabel.html` + `.svg` + `.png`
- `PA/docs/System design/04-ERD/erd_sistem_dinamis.html` + `.svg` + `.png`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Menunggu konfirmasi user atas seluruh diagram yang telah di-render ulang sebelum lanjut ke tahap penulisan/bab berikutnya.

---

## [2026-10-22 17:54] Light Mode untuk Seluruh Diagram HTML (Arsitektur & ERD Per-Modul)

**Status:** Selesai
**Dikerjakan:**
- `01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.html` diubah dari tema gelap ke terang. Seluruh nilai warna diganti (body, kanvas, header, garis panah, panel, label tier), sedangkan koordinat, ukuran, dan urutan elemen SVG tidak disentuh — tata letak diagram tetap identik.
- 5 berkas ERD per-modul pada `draft/12_erd_multi_tenant_global/permodule/` dipaksa light mode lewat `data-mode="light"` + `color-scheme: light`, supaya tidak lagi mengikuti pengaturan gelap sistem operasi.
- 6 diagram HTML lain (Arsitektur Terpadu, DFD Level 0, DFD Level 1, ERD 13 Tabel, ERD Sistem Dinamis) ditinjau dan sudah terang, sehingga tidak diubah.
- Ekspor `.svg` dan `.png` dibangun ulang agar sinkron dengan HTML terang: `arsitektur_backend_modulith` (1210×1160) dan `arsitektur_terpadu` (1400×1530).
**File yang diubah:**
- `PA/docs/System design/01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.html` + `.svg` + `.png`
- `PA/docs/System design/01-Gambaran-umum/01_arsitektur_keseluruhan/arsitektur_terpadu.svg` + `.png`
- `PA/docs/System design/draft/12_erd_multi_tenant_global/permodule/erd_1_auth_rbac.html`
- `PA/docs/System design/draft/12_erd_multi_tenant_global/permodule/erd_2_kamar_jadwal_tamu.html`
- `PA/docs/System design/draft/12_erd_multi_tenant_global/permodule/erd_3_keuangan.html`
- `PA/docs/System design/draft/12_erd_multi_tenant_global/permodule/erd_4_maintenance.html`
- `PA/docs/System design/draft/12_erd_multi_tenant_global/permodule/erd_5_setting_pendukung.html`
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/03_logs/PROGRESS_LOG.md`
- `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Insert gambar di BAB 3 (`PA/docs/modules/bab3/README.md`) otomatis memakai berkas `.png` terbaru, sehingga tidak ada perubahan naskah yang diperlukan.
**Catatan/masalah:**
- Folder `draft/` adalah arsip rancangan lama (superseded), penyesuaian warna di sana hanya agar tampilan konsisten saat dokumen dibuka.

---

## [2026-10-21 19:15] Rekonstruksi Ulang BAB 3: Fokus Desain Sistem & Diagram Fungsional

**Status:** Selesai
**Dikerjakan:**
- Mengarsipkan draf lama BAB 3 yang memuat detail teknis berlebih (endpoint JSON, docker-compose, JSON schema) ke `PA/docs/modules/bab3/DRAFT_v1_2026-10-21.md`.
- Memperbarui label "Laravel 11 API" menjadi "NestJS API" pada diagram `c4_level3_flutter_clean_architecture.svg` dan merender ulang versi `.png`.
- Menulis ulang `PA/docs/modules/bab3/README.md` secara bertahap dengan asistensi review per subbab mengikuti gaya penulisan natural Indonesia:
  1. §3.1 Deskripsi Solusi (6 pilar perbaikan sistem, Tabel 3.1 Daftar Fitur F01–F17).
  2. §3.2 Desain Sistem (Arsitektur Terpadu 4 lapis, Dekomposisi 3-Tier NestJS 9 modul, dan Clean Architecture Flutter Web — Gambar 3.1 s/d 3.3).
  3. §3.3 Alur Proses Bisnis (9 alur proses bisnis sequence/flowchart berurutan — Gambar 3.4 s/d 3.12).
  4. §3.4 Use Case Diagram (Spesifikasi peran pengguna & pemetaan modul — Gambar 3.13 placeholder).
  5. §3.5 Data Flow Diagram (DFD Level 0 dengan 7 entitas luar, DFD Level 1 dengan 10 proses dan 13 data store terisolasi — Gambar 3.14 & 3.15).
  6. §3.6 Activity Diagram (Penjelasan alur dinamis alokasi sewa dan komplain fasilitas — Gambar 3.16 & 3.17 placeholder).
  7. §3.7 Rancangan Basis Data (ERD 13 tabel PostgreSQL, Kamus Data 13 tabel, serta 9 aturan integritas validasi — Gambar 3.18).
  8. §3.8 Rancangan Antarmuka Pengguna (Deskripsi dasbor pemilik, dasbor pengelola, dan portal penghuni — Gambar 3.19 s/d 3.21 placeholder).
- Memperbarui helper `figures_to_images.py` agar otomatis memetakan referensi `.svg` ke `.png`.
**File yang diubah:**
- `PA/docs/modules/bab3/README.md`
- `PA/docs/modules/bab3/DRAFT_v1_2026-10-21.md` (arsip draf lama)
- `PA/docs/System design/01-Gambaran-umum/03_arsitektur_frontend/c4_level3_flutter_clean_architecture.svg` dan `.png`
- `PA/docs/modules/figures_to_images.py`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/00_overview/STATE.md`
- `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Pembuatan aset visual untuk 6 diagram yang masih berstatus placeholder (Use Case, 2 Activity Diagram, dan 3 Mockup UI).
- Integrasi naskah BAB 1 s/d BAB 5 ke dalam pipeline build DOCX.

---

## [2026-10-21 16:05] Audit dan Penyelarasan Konsistensi BAB 3 terhadap Desain Final

**Status:** Selesai
**Dikerjakan:**
- Menjalankan audit silang antara naskah BAB 3 dengan diagram HTML, diagram Mermaid, dan dokumen desain (ADR-007, ADR-011, ADR-012, DESAIN_REWRITE_FASE1).
- Menyamakan nama modul pada Tabel 3.1 dengan sembilan modul pada Tabel 3.7 dan kedua diagram arsitektur; F07 kini ditandai sebagai fungsi baca agregat di atas modul Lease dan Room, bukan modul tersendiri.
- Menyamakan story points Tabel 3.2 dengan penjumlahan Tabel 3.3: 21, 21, 27, 26 poin dengan total 95 poin, sebelumnya tertulis 26, 30, 32, 26 dan 114 poin.
- Menambahkan daftar sembilan event antar modul beserta penerbit dan penanganinya, mencakup `LeaseCreated`, `InvoiceIssued`, `PaymentSettled`, `InvoiceOverdue`, `RoomDamaged`, `RoomRepaired`, `GuestCheckedOut`, `AssetDamagedOrLost`, dan `MaintenanceServiceCompleted`.
- Menyamakan path endpoint pada Tabel 3.17 dengan path yang dipakai diagram Mermaid, dan melengkapi tabel dengan endpoint yang baru muncul pada diagram.
- Menomori ulang sembilan gambar agar berurutan sesuai kemunculan dalam naskah; sebelumnya diagram BPMN bernomor 3.6 sampai 3.9 berada sebelum diagram DFD 3.3 sampai 3.5.
- Menyesuaikan path pada lima berkas Mermaid: `api/finance/expenses` menjadi `api/expenses`, `api/finance/invoices` menjadi `api/invoices`, `api/finance/reports/cashflow` menjadi `api/dashboard/summary`, `api/mcp/rpc` menjadi `/mcp/tools/call`, dan dua endpoint tamu menjadi `POST /api/guests/{id}/check-in` serta `POST /api/guests/{id}/checkout`. Diagram konsultasi AI kini mencantumkan keempat tool yang tersedia.
- Hasil audit akhir: sembilan modul, tiga belas tabel, sepuluh proses DFD, sembilan event, story points, nomor tabel 1 sampai 21, nomor gambar 1 sampai 9, dan seluruh berkas rujukan konsisten.
**File yang diubah:**
- `PA/docs/modules/bab3/README.md`
- `PA/docs/System design/02-BPMN/*/*.mmd` dan `*.png`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Tiga fitur (F02, F11, F13) belum memiliki tabel pada skema 13 tabel dan ditandai sebagai perluasan skema.
- Daftar Gambar dan Daftar Tabel belum dibuat pada dokumen akhir.
- Blocker sitasi `[36]`, `[41]`, dan urutan kemunculan `[1]` masih terbuka.
**Catatan/masalah:**
- Naskah kini 8.047 kata dengan 21 tabel dan 9 gambar.

---

## [2026-10-21 15:35] Pipeline Build Docx: Render Diagram dan Sisipkan Gambar ke Naskah

**Status:** Selesai
**Dikerjakan:**
- Menambah `PA/docs/modules/figures_to_images.py`: merender diagram Mermaid (mermaid-cli) dan diagram HTML (headless Edge, SVG diambil dari DOM lalu dirender ulang) menjadi PNG, serta mengubah catatan gambar pada markdown menjadi embed gambar.
- Menambah `PA/docs/modules/build-docx.sh`: pipeline empat langkah, yaitu render diagram, penggabungan BAB 1 sampai BAB 5 beserta Daftar Pustaka, penyisipan gambar, dan konversi ke docx memakai Pandoc dengan Daftar Isi otomatis.
- Memperbaiki tiga cacat pada perekaman diagram HTML: pilihan elemen SVG mengambil ikon tombol dan bukan diagram, atribut namespace `xmlns` hilang saat serialisasi DOM, dan ukuran jendela render membuat gambar bersisip ruang kosong.
- Rujukan Gambar 2.14 pada BAB 2 diarahkan ke lokasi baru `02-BPMN/09_konsultasi_ai_mcp/`.
- Menghasilkan `PA/docs/modules/ProyekAkhir_PA.docx` (86 halaman, 9 gambar tertanam) sebagai uji pipeline; berkas ini dapat dihapus karena naskah akan dibangun ulang dengan template kampus.
**File yang diubah:**
- `PA/docs/modules/figures_to_images.py` (baru)
- `PA/docs/modules/build-docx.sh` (baru)
- `PA/docs/modules/bab2/README.md`
- `PA/docs/System design/**/*.png` dan `*.svg` (hasil render)
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- `template_pens.docx` belum ada di `PA/docs/modules/`, sehingga konversi memakai style bawaan Pandoc. Setelah template tersedia, pipeline memakainya secara otomatis.
- Tiga fitur (F02, F11, F13) masih tanpa tabel pada skema 13 tabel.
- `04-ERD/erd_sistem_dinamis.html` versi lama dan folder `System design/draft/` belum diarsipkan.
**Catatan/masalah:**
- Berkas `full_draft.md` dan `Proposal_Proyek_Akhir_Bagus.docx` milik pengguna ditulis ulang oleh pipeline baru; isi keduanya setara.

---

## [2026-10-21 14:05] Penyelarasan Diagram BAB 3: 5 Berkas HTML, 9 Diagram Mermaid, dan Render PNG

**Status:** Selesai
**Dikerjakan:**
- `01-Gambaran-umum/01_arsitektur_keseluruhan/arsitektur_terpadu.html` (baru): diagram arsitektur terpadu empat lapis — tiga dasbor Flutter Web, adapter Keycloak OIDC, REST API NestJS, MCP Server, sembilan modul pada tiga tier, module gateway, adapter keluar, dan PostgreSQL.
- `01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.html` (diperbarui): 4 modul inti dan 5 modul bisnis sesuai ADR-007, PostgreSQL, NestJS Guard JWT, Keycloak OpenID Connect.
- `03-DFD/dfd_level_0_context.html` (diperbarui): Keycloak ditambahkan sebagai entitas luar ketujuh, seluruh label aliran diselaraskan.
- `03-DFD/dfd_level_1_dekomposisi.html` (diperbarui): 10 proses dan 13 data store sesuai kamus data, ditambah entitas Teknisi dan Model Bahasa AI.
- `04-ERD/erd_13_tabel.html` (baru): ERD 13 tabel pada sembilan panel modul; dua FK fisik digambar, sisanya ditandai soft-reference.
- Sembilan berkas `.mmd` pada `02-BPMN/`: istilah usang diganti (Modul Schedule menjadi Lease, Frontend UI Web/Mobile menjadi Flutter Web, event Occupancy menjadi Lease, MySQL menjadi PostgreSQL, status kamar diseragamkan), lalu dirender menjadi PNG 3x di folder masing-masing memakai mermaid-cli.
- Alur alokasihunian ditulis ulang mengikuti desain final: sewa bulanan, validasi minimum sewa gedung, penguncian baris, dan payment barrier Finance.
- Tabel katalog BPMN dan Tabel proses DFD Level 1 diselaraskan; penomoran tabel kini 3.1 sampai 3.21 berurutan.
**File yang diubah:**
- `PA/docs/System design/01-Gambaran-umum/01_arsitektur_keseluruhan/arsitektur_terpadu.html` (baru)
- `PA/docs/System design/01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.html`
- `PA/docs/System design/03-DFD/dfd_level_0_context.html`
- `PA/docs/System design/03-DFD/dfd_level_1_dekomposisi.html`
- `PA/docs/System design/04-ERD/erd_13_tabel.html` (baru)
- `PA/docs/System design/02-BPMN/*/*.mmd` dan `*.png`
- `PA/docs/modules/bab3/README.md`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Tiga fitur belum memiliki tabel pada skema 13 tabel, yaitu F02 peran kustom, F11 pengeluaran operasional, dan F13 pemeliharaan rutin berkala. Ketiganya ditandai pada diagram Mermaid dan dicatat pada naskah sebagai perluasan skema.
- `04-ERD/erd_sistem_dinamis.html` versi lama 21 tabel masih ada dan belum diarsipkan.
- `System design/draft/` masih memuat versi lama tiga diagram BPMN dan use case.
- `docs-generator.sh` belum merender Mermaid menjadi gambar saat konversi ke docx. mermaid-cli sudah terpasang, tinggal menambahkan langkah render.
**Catatan/masalah:**
- Mesin layout ERD yang lama tidak dapat menggambar relasi lintas modul, sehingga FK `buildings.owner_id` hanya ditandai lewat tag kolom.

---

## [2026-10-21 13:35] Penyesuaian Format Diagram BAB 3 (HTML untuk Gambaran Umum, DFD, ERD; Mermaid untuk BPMN)

**Status:** Selesai
**Dikerjakan:**
- Menyesuaikan seluruh rujukan gambar di `PA/docs/modules/bab3/README.md` mengikuti klarifikasi format: gambaran umum, DFD, dan ERD memakai HTML, sedangkan BPMN memakai notasi Mermaid pada berkas `.mmd`.
- Gambar yang dipertahankan sembilan buah: 3.1 arsitektur terpadu (HTML), 3.2 dekomposisi modulith 3-tier (HTML), 3.3 DFD Level 0 (HTML), 3.4 DFD Level 1 (HTML), 3.5 ERD 13 tabel (HTML), 3.6 alokasi penempatan (Mermaid), 3.7 penagihan dan pembayaran (Mermaid), 3.8 laporan kerusakan (Mermaid), 3.9 konsultasi AI (Mermaid).
- Rujukan gambar yang dihapus: alur kerja Scrum, papan sprint, sequence OIDC, dua diagram aktivitas, sequence reservasi, use case global, tiga mockup antarmuka, dan komposisi container. Uraian teks pada §3.4.4, §3.4.5, §3.5.1, §3.7, dan §3.9 tetap dipertahankan.
- Menambah Tabel 3.12 berisi katalog sembilan diagram BPMN beserta fitur dan alur utamanya.
- Memindahkan `bpmn_konsultasi_ai_mcp.mmd` dari `System design/draft/06_bpmn_konsultasi_ai_mcp/` ke `System design/02-BPMN/09_konsultasi_ai_mcp/` agar sejajar dengan delapan alur lain.
- Memperbaiki satu karakter rusak pada `PA/docs/modules/referensi/README.md` ("Dilarang添加 referensi" menjadi "Dilarang menambahkan referensi").
**File yang diubah:**
- `PA/docs/modules/bab3/README.md`
- `PA/docs/System design/02-BPMN/09_konsultasi_ai_mcp/bpmn_konsultasi_ai_mcp.mmd` (pemindahan)
- `PA/docs/modules/referensi/README.md`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Empat berkas HTML yang sudah ada masih menggambarkan arsitektur lama: `arsitektur_backend_modulith.html`, `dfd_level_0_context.html`, `dfd_level_1_dekomposisi.html`, dan `erd_sistem_dinamis.html`.
- `arsitektur_terpadu.html` dan `erd_13_tabel.html` belum dibuat.
- Sembilan berkas Mermaid masih memakai istilah lama seperti Modul Schedule dan Frontend UI Web/Mobile.
- Pipeline `docs-generator.sh` belum merender Mermaid menjadi gambar saat konversi ke docx.
**Catatan/masalah:**
- Nomor tabel pada naskah kini 3.1 sampai 3.21 dan nomor gambar 3.1 sampai 3.9, keduanya berurutan tanpa lompatan.

---

## [2026-10-21 13:09] Penyelarasan Ulang Teks BAB 3 ke Arsitektur Final (NestJS, Keycloak, PostgreSQL, 13 Tabel)

**Status:** Selesai untuk bagian teks; 19 diagram HTML menyusul
**Dikerjakan:**
- Menulis ulang `PA/docs/modules/bab3/README.md` (5.341 menjadi 7.609 kata) agar konsisten dengan ADR-007, ADR-011, dan ADR-012.
- Mengganti seluruh kotak ASCII dan tabel ASCII menjadi tabel markdown (20 tabel) dan 19 rujukan gambar bernomor berurutan.
- Menambahkan bagian yang sebelumnya belum ada: alur OIDC dan JWKS (§3.3.3), struktur direktori backend (§3.3.2), dua diagram aktivitas (§3.4.4-3.4.5), use case UC-03 dan UC-05, DFD Level 0 dan Level 1, rancangan Docker Compose (§3.9), timeline delapan minggu (§3.10.1), dan instrumen kuesioner (§3.10.2).
- Memperbarui istilah usang: Laravel menjadi NestJS, Spatie menjadi Keycloak OIDC, MySQL menjadi PostgreSQL, modul Schedule menjadi Lease, 12 modul menjadi 9 modul, 41 tabel menjadi 13 tabel, durase harian dan tahunan menjadi bulanan saja, header `X-Building-ID` menjadi klaim `building_id` pada token, serta Pest dan deptrac menjadi Jest, Supertest, dan ESLint.
- Memindahkan desain lama (ERD 41 tabel, matriks 12 modul, kamus data 6 tabel) ke `PA/docs/modules/bab3/ARSIP_DESAIN_LAMA.md` supaya isi lama tidak hilang tetapi tidak lagi mengganggu alur naskah.
**File yang diubah:**
- `PA/docs/modules/bab3/README.md`
- `PA/docs/modules/bab3/ARSIP_DESAIN_LAMA.md` (baru)
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/00_overview/STATE.md`
- `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- 19 diagram dan mockup HTML belum dibuat; lokasi berkas target sudah disebut pada setiap rujukan gambar di naskah.
- Diagram lama di `PA/docs/System design/` masih menggambarkan arsitektur lama (12 modul, 41 tabel) dan perlu digantikan.
- Blocker sitasi belum dibereskan: `[36]` dan `[41]` dipakai di BAB 2 tetapi tidak ada di daftar pustaka, dan urutan kemunculan di BAB 1 masih dimulai dari `[2]`.
**Catatan/masalah:**
- Label tabel memakai pola `**Tabel 3.x - Judul**` agar tetap terbaca di markdown; pipeline docx perlu membaca pola ini atau dikonversi ke `custom-style`.
- Dua berkas docx hasil percobaan sebelumnya (`ProyekAkhir_BAB1_BAB2_v0.4.docx` dan `ProyekAkhir_PA_lengkap_v0.5.docx`) masih ada di `PA/docs/` dan dapat dihapus bila tidak diperlukan.

---

## [2026-10-21 12:37] Perbaikan Paket DOCX v0.4: Relasi Footer Hilang

**Status:** Selesai
**Dikerjakan:**
- Menemukan penyebab `ProyekAkhir_BAB1_BAB2_v0.4.docx` tidak bisa dibuka di Pages dan Google Docs: `document.xml` merujuk `rIdFtr2` (footer halaman pertama) tetapi relasi itu tidak tertulis di `word/_rels/document.xml.rels`. Paket OOXML jadi tidak konsisten.
- Menambahkan relasi `rIdFtr2` beserta part `word/footer2.xml`, lalu memperbaiki urutan elemen `w:shd` pada style Source Code.
- Memvalidasi ulang paket: content type setiap part, seluruh relasi dan target, semua `r:id`/`r:embed`, urutan elemen `pPr`/`rPr`/`sectPr`/`style`/`tblPr`/`tcPr`, serta well-formed XML. Hasil: 0 masalah.
- Menguji buka file di Pages 14.4 lewat AppleScript: dokumen berhasil dibuka.
**File yang diubah:**
- `PA/docs/ProyekAkhir_BAB1_BAB2_v0.4.docx` (digenerate ulang)
**Dokumen yang diupdate:**
- `PA/docs/03_logs/CHANGELOG.md`
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Menunggu konfirmasi user apakah file sudah bisa dibuka di Google Docs.
- Blocker sitasi (`[36]`, `[41]`, urutan `[1]`) masih terbuka.
**Catatan/masalah:**
- Diagnosis awal (aplikasi Google Drive sebagai penyebab) keliru; file memang cacat pada relasi footer.

---

## [2026-10-21 12:26] Generate DOCX BAB 1 + BAB 2 (v0.4) via Pandoc

**Status:** Sebagian (draft docx jadi, dua blocker sitasi belum dibereskan)
**Dikerjakan:**
- Menyusun pipeline Markdown -> DOCX dengan Pandoc 3.12.1 mengikuti `PA/docs/01_guides/docs-convertion.md`.
- Membuat `reference.docx` kustom: A4, margin 4-4-3-3 cm, Times New Roman 12 pt, spasi 1,5, Heading 1 kapital di tengah + mulai halaman baru, Heading 2-3 bold hitam, caption 10 pt, tabel berbingkai 10 pt, daftar pustaka hanging indent.
- Menyusun cover, Daftar Isi (field TOC yang dimuat Word saat dibuka), nomor halaman romawi untuk front matter dan arab untuk isi.
- Menggabungkan `modules/bab1/README.md` + `modules/bab2/README.md` + `modules/referensi/DAFTAR_PUSTAKA_LENGKAP.md` menjadi satu dokumen.
- Gambar 2.2, 2.4, 2.5 disisipkan dari `System design/`; 11 gambar lain ditandai "(belum tersedia)".
- Menambahkan caption `Tabel 1.1 Empat Proposal Previous Work` dan `Tabel 2.1 Penelitian Terkait` di dokumen hasil (belum ditulis di markdown sumber).
- Memperbaiki list yang menempel pada paragraf pengantar agar dikenali Pandoc (hanya di salinan build, sumber tidak diubah).
**File yang diubah:**
- `PA/docs/ProyekAkhir_BAB1_BAB2_v0.4.docx` (baru)
**Dokumen yang diupdate:**
- `PA/docs/03_logs/CHANGELOG.md`
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Blocker sitasi: urutan kemunculan di body dimulai dari `[2]`, bukan `[1]`. `[36]` dan `[41]` dipakai di BAB 2 tetapi tidak ada di `DAFTAR_PUSTAKA_LENGKAP.md` (28 entri).
- 11 gambar BAB 2 belum tersedia.
- Daftar Gambar dan Daftar Tabel belum dibuat (butuh caption ber-SEQ field).
- Pipeline build masih di direktori sementara, belum disimpan di repo.
**Catatan/masalah:**
- Isi naskah markdown tidak diubah. Semua transformasi (caption tabel, gambar, perbaikan list) hanya terjadi di salinan build.
- Layout belum diverifikasi visual di Word/LibreOffice (keduanya tidak terpasang di mesin ini).

---

## [2026-10-18 11:15] Rekonstruksi Penuh BAB 3: NestJS Modular Monolith, BPMN, DFD, ERD 13 Tabel, & Kontrak REST/MCP

**Status:** Selesai
**Dikerjakan:**
- Menulis ulang `PA/docs/modules/bab3/README.md` (Metodologi dan Perancangan Sistem) sesuai arsitektur NestJS, Keycloak OIDC, MCP AI, Flutter Web, dan ERD 13 tabel domain bersih.
**File yang diubah:**
- `PA/docs/modules/bab3/README.md`
**Belum selesai / next steps:**
- Tinjau bersama naskah BAB 3
- Perbarui diagram arsitektur visual / SVG bila diperlukan
- Lanjut ke persiapan implementasi / scaffolding backend NestJS

---

## [2026-10-10 15:11] Penyelesaian Desain Konseptual & Penjadwalan Revisi BAB 1-3

**Status:** Selesai
**Dikerjakan:**
- Mengonfirmasi bahwa seluruh bekal konseptual sistem untuk sidang proposal (Daftar Fitur, BPMN, DFD, ERD, dan Arsitektur Backend) telah selesai dirancang dan disetujui.
- Menambahkan task "Revisi Naskah Modul BAB 1 - BAB 3" ke dalam antrean (Next Steps) di `STATE.md`. Task ini akan dikerjakan pada sesi berikutnya, untuk menyelaraskan isi naskah skripsi dengan rancangan sistem terbaru.
**File yang diubah:**
- `PA/docs/00_overview/STATE.md`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Menulis/Merevisi naskah `PA/docs/modules/bab1/` hingga `bab3/` (Sesi Berikutnya).

---

## [2026-10-10 15:06] Keputusan Arsitektur: Adapter Pattern untuk Integrasi Eksternal (ADR-010)

**Status:** Selesai
**Dikerjakan:**
- Mencatat keputusan strategis (ADR-010) terkait penanganan layanan pihak ketiga (Midtrans, WhatsApp/Fonnte, Email).
- Menyepakati penggunaan pola **Hexagonal Architecture (Ports and Adapters)** untuk menghindari *vendor lock-in*. Modul bisnis tidak akan memanggil vendor secara langsung (hardcode), melainkan melalui *Interfaces* dan *Adapters*.
- Sengaja **tidak mengubah diagram arsitektur** pada turn ini karena User sedang mendesain diagramnya sendiri.
**Dokumen yang diupdate:**
- `Docs/03_logs/DECISIONS.md` (Menambahkan ADR-010)
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Menunggu hasil desain diagram arsitektur final yang sedang disesuaikan oleh user.

---

## [2026-10-10 15:04] ADR-010: Pola Integrasi Pihak Ketiga & Update Arsitektur

**Status:** Selesai
**Dikerjakan:**
- Mencatat keputusan arsitektural (ADR-010) terkait penggunaan **Ports and Adapters (Gateway Pattern)** untuk integrasi layanan pihak ketiga (Midtrans, Fonnte/SMTP).
- Menghindari *vendor lock-in* dan menerapkan *Dependency Inversion* menggunakan antarmuka dan adapter (misal: `PaymentGatewayContract` $\rightarrow$ `MidtransAdapter`).
- Memperbarui diagram HTML arsitektur backend untuk menyisipkan layer **External Integration Adapters** sebelum menembak ke API eksternal.
**File yang diubah:**
- `PA/docs/System design/01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.html`
**Dokumen yang diupdate:**
- `Docs/03_logs/DECISIONS.md`
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Tahap perencanaan desain selesai, bersiap menuju implementasi atau pembahasan komponen sistem lain.

---

## [2026-10-10 14:52] Penggabungan Kelengkapan Diagram Arsitektur

**Status:** Selesai
**Dikerjakan:**
- Mendesain ulang `arsitektur_backend_modulith.html` dengan menggabungkan kelengkapan dari desain kolom (ada layer Klien, Adapter API, Database MySQL, Midtrans, dan API WhatsApp/Email).
- Mempertahankan struktur visual yang simpel dan jelas bergaya "puzzle" (Modul Core di sayap kiri, Opsional di sayap kanan, dan Gateway di tengah).
**File yang diubah:**
- `PA/docs/System design/01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.html`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Menunggu konfirmasi final mengenai hasil penggabungan arsitektur ini.

---

## [2026-10-10 14:48] Revisi Desain Visual Diagram Arsitektur

**Status:** Selesai
**Dikerjakan:**
- Mendesain ulang `arsitektur_backend_modulith.html` untuk kembali mengikuti gaya visual dari desain lama (tata letak puzzle dengan node kiri-kanan terhubung ke Module Gateway di tengah).
- Menghapus referensi teknologi spesifik (Laravel) karena framework backend belum diputuskan final.
- Menyesuaikan 5 modul Core di sisi kiri dan 6 modul Opsional (termasuk MCP Adapter) di sisi kanan.
**File yang diubah:**
- `PA/docs/System design/01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.html`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Menunggu konfirmasi kelayakan bentuk visual yang baru ini.

---

## [2026-10-10 14:45] Pembaruan Diagram Arsitektur Backend (Modular Monolith)

**Status:** Selesai
**Dikerjakan:**
- Membuat diagram arsitektur backend interaktif baru di `arsitektur_backend_modulith.html` menggunakan konvensi HTML-first SVG export.
- Menyesuaikan struktur dengan **10 Modul** (5 Core + 5 Optional) sesuai dengan rancangan terbaru di `ARCHITECTURE.md`.
- Menggantikan posisi Sanctum Auth dengan **Keycloak IAM** (External SSO) pada adapter layer diagram.
- Memperbarui `hierarki_3_tier_modulith.mmd` untuk menjaga konsistensi dengan perubahan struktur modul dan Keycloak.
**File yang diubah:**
- `PA/docs/System design/01-Gambaran-umum/02_arsitektur_backend/arsitektur_backend_modulith.html`
- `PA/docs/System design/01-Gambaran-umum/02_arsitektur_backend/hierarki_3_tier_modulith.mmd`
**Dokumen yang diupdate:**
- `Docs/03_logs/PROGRESS_LOG.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Meminta review user untuk diagram arsitektur backend baru.
- Menunggu konfirmasi user mengenai field `building_id` di tabel role (seperti log sebelumnya).
**Catatan/masalah:**
- Tidak ada masalah. Layout diagram kini lebih ringkas dan sesuai dengan standar yang diminta.

---

## [2026-10-10 14:25] Penyempurnaan DFD Level 0 & Level 1 ke Standar Akademis Murni (3 Kolom Sesuai Contoh Gambar 2, 3, 4)

**Status:** Selesai (Standar Akademis Terverifikasi, Sangat Rapi, & Terbaca Jelas)
**Dikerjakan:**
- **Penyusunan Ulang DFD Level 0 ([`dfd_level_0_context.html`](file:///Users/allvvnt/alfianSpace/Kampus/PA-Management-kost/PA/docs/System%20design/DFD/dfd_level_0_context.html)):**
  - Mengubah notasi proses sentral menjadi Lingkaran (*Bubble*) murni bernomor `0.0 SISTEM INFORMASI MANAJEMEN PROPERTI & HUNIAN DINAMIS` sesuai standar Yourdon & DeMarco (Gambar 4).
  - Entitas luar persegi panjang di kiri (Pemilik, Pengelola, Penghuni) dan kanan (Midtrans, WhatsApp Gateway, AI Client).
  - Aliran panah siku orthogonal dengan pembeda tegas: Garis Biru (Input ke Sistem) & Garis Merah (Output ke Entitas).
- **Penyusunan Ulang DFD Level 1 ([`dfd_level_1_dekomposisi.html`](file:///Users/allvvnt/alfianSpace/Kampus/PA-Management-kost/PA/docs/System%20design/DFD/dfd_level_1_dekomposisi.html)):**
  - Menerapkan format 3 kolom presisi sesuai referensi baku pengguna (Gambar 3):
    1. **Kolom Kiri (Data Store):** Notasi 2 garis horizontal paralel terbuka (`D1` s/d `D6`).
    2. **Kolom Tengah (Proses):** Simbol Lingkaran bertingkat (`1.0` s/d `6.0`).
    3. **Kolom Kanan (Entitas Luar):** Simbol Persegi Panjang (Pemilik, Pengelola, Penghuni, Layanan Luar).
  - Mengatur aliran data rapi tanpa kusut:
    - Garis **Biru** untuk Aliran Masuk (*Input / Read Query*).
    - Garis **Merah** untuk Aliran Keluar (*Output / Write Mutation / Response*).
    - Legenda Input (Biru) & Output (Merah) di pojok kanan atas serta judul `DFD LEVEL 1` (bold underline) di kiri atas.
- **Penyelarasan Naskah & Skrip Pendukung:**
  - Mengupdate [`DFD_LEVEL_1_DEKOMPOSISI.mmd`](file:///Users/allvvnt/alfianSpace/Kampus/PA-Management-kost/PA/docs/System%20design/DFD/DFD_LEVEL_1_DEKOMPOSISI.mmd) dan [`README.md`](file:///Users/allvvnt/alfianSpace/Kampus/PA-Management-kost/PA/docs/System%20design/DFD/README.md) agar selaras dengan dekomposisi 6 proses fungsional dan matriks 6 data store terisolasi.
  - Memastikan tombol **Download SVG** dan **Download PNG (2x High-Res)** berfungsi sempurna untuk disematkan ke naskah skripsi (.docx).
**File yang diubah:**
- `PA/docs/System design/DFD/dfd_level_0_context.html`
- `PA/docs/System design/DFD/dfd_level_1_dekomposisi.html`
- `PA/docs/System design/DFD/DFD_LEVEL_1_DEKOMPOSISI.mmd`
- `PA/docs/System design/DFD/README.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/03_logs/PROGRESS_LOG.md`
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`, `PA/docs/System design/DFD/README.md`
**Belum selesai / next steps:**
- Melanjutkan ke Step 4: Spesifikasi Kontrak API REST & Skema Event Bus antar-modul di `PA/docs/System design/API/`.

---

## [2026-10-10 14:15] Pembuatan Visualizer HTML Interaktif untuk DFD & ERD dengan Fitur Export SVG & PNG

**Status:** Selesai (Rapi, Ringkas, & Siap Dokumen A4)
**Dikerjakan:**
- Merancang visualizer HTML interaktif mandiri (*zero external dependencies*) dengan estetika modern, layout ringkas horizontal, dan tipografi jelas yang pas untuk format dokumen:
  1. [`dfd_level_0_context.html`](PA/docs/System%20design/DFD/dfd_level_0_context.html): Implementasi persis referensi visual pengguna (Kartu hijau mint di kiri, pill ungu sentral, kartu abu-abu di kanan, dan label aliran horizontal rapi).
  2. [`dfd_level_1_dekomposisi.html`](PA/docs/System%20design/DFD/dfd_level_1_dekomposisi.html): Visualizer 9 proses domain dan 9 data store terisolasi dengan pembagian zona Core vs Opsional.
  3. [`erd_sistem_dinamis.html`](PA/docs/System%20design/ERD/erd_sistem_dinamis.html): Visualizer model data 21 entitas dengan tab "Diagram Ringkas A4" (overview modular) dan "Kamus Tabel Lengkap" (detail atribut, PK, FK, soft-ref).
- Menyematkan tombol **Download SVG** (vektor loss-less) dan **Download PNG (2x High-Res)** pada setiap berkas HTML untuk memudahkan ekspor ke naskah skripsi (.docx).
- Memperbarui dokumentasi `PA/docs/System design/DFD/README.md` dan `PA/docs/System design/ERD/README.md`.
**File yang diubah:**
- `PA/docs/System design/DFD/dfd_level_0_context.html`, `PA/docs/System design/DFD/dfd_level_1_dekomposisi.html`, `PA/docs/System design/ERD/erd_sistem_dinamis.html`, `PA/docs/System design/DFD/README.md`, `PA/docs/System design/ERD/README.md`, `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`, `PA/docs/System design/DFD/README.md`, `PA/docs/System design/ERD/README.md`
**Belum selesai / next steps:**
- Melanjutkan ke Step 4: Spesifikasi Kontrak API REST & Skema Event Bus antar-modul di `PA/docs/System design/API/`.

---

## [2026-10-10 13:58] Step 3: Perumusan Model Data (ERD Dinamis) & Aliran Data (DFD L0 & L1)

**Status:** Selesai (Dirumuskan & Didokumentasikan Lengkap)
**Dikerjakan:**
- **Penetapan Status Folder `draft/`:** Menandai seluruh subfolder lama (04–16) di `PA/docs/System design/draft/` sebagai arsip legacy (*obsolete / superseded*) pasca-keputusan full rewrite (ADR-007 & ADR-008).
- **Perumusan Model Data (Step 3A - ERD Dinamis):**
  - Membuat diagram Mermaid [`ERD_SISTEM_DINAMIS.mmd`](PA/docs/System%20design/ERD/ERD_SISTEM_DINAMIS.mmd) dengan 21 entitas logis yang terbagi ke dalam 9 modul domain (Core M1–M4 & Opsional O1–O5).
  - Menerapkan arsitektur *Modular Monolith* dengan **nol physical foreign key lintas modul** (komunikasi antar modul murni *soft reference* terindeks + Domain Event Bus).
  - Menerapkan pemisahan tegas antara fisik kamar (`rooms`, `room_types`, `room_images`) dan dimensi waktu sewa/alokasi (`occupancies`, `occupancy_members`), serta isolasi multi-tenant (`building_id`).
  - Menyusun Kamus Data komprehensif 21 tabel di [`PA/docs/System design/ERD/README.md`](PA/docs/System%20design/ERD/README.md).
- **Perumusan Aliran Data (Step 3B - DFD Level 0 & Level 1):**
  - Membuat Diagram Konteks Level 0 [`DFD_LEVEL_0_CONTEXT.mmd`](PA/docs/System%20design/DFD/DFD_LEVEL_0_CONTEXT.mmd) memetakan interaksi 6 entitas eksternal (Owner, Admin, Resident, Midtrans, WhatsApp/Email Gateway, External AI Client/MCP).
  - Membuat Diagram Dekomposisi Fungsional Level 1 [`DFD_LEVEL_1_DEKOMPOSISI.mmd`](PA/docs/System%20design/DFD/DFD_LEVEL_1_DEKOMPOSISI.mmd) memetakan 9 proses fungsional domain dan 9 data store terisolasi (`D1` s/d `D9`).
  - Menyusun spesifikasi aliran data lengkap di [`PA/docs/System design/DFD/README.md`](PA/docs/System%20design/DFD/README.md).
- Memperbarui katalog master [`PA/docs/System design/README.md`](PA/docs/System%20design/README.md) dan sinkronisasi status roadmap di `Docs/00_overview/STATE.md` serta `PA/docs/00_overview/STATE.md`.
**File yang diubah:**
- `PA/docs/System design/draft/README.md`, `PA/docs/System design/ERD/**`, `PA/docs/System design/DFD/**`, `PA/docs/System design/README.md`, `Docs/00_overview/STATE.md`, `PA/docs/00_overview/STATE.md`, `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`, `Docs/00_overview/STATE.md`, `PA/docs/00_overview/STATE.md`, `PA/docs/System design/README.md`
**Belum selesai / next steps:**
- Melanjutkan ke Step 4: Spesifikasi Kontrak API REST & Skema Event Bus antar-modul di `PA/docs/System design/API/`.

---

## [2026-10-10 13:53] Eliminasi Folder Diagrams & Pembaruan Menyeluruh Seluruh Pointer Dokumen ke System design

**Status:** Selesai (100% Bersih & Sinkron)
**Dikerjakan:**
- Menghapus symlink/folder `PA/docs/diagrams` secara permanen sehingga tidak ada lagi folder bernama `diagrams` di lingkungan proyek.
- Memperbarui seluruh pointer dokumen aktif yang sebelumnya merujuk ke `diagrams` menjadi `PA/docs/System design/`:
  - `PA/docs/README.md`: Menambahkan `System design/` pada bagan struktur pohon dokumen.
  - `PA/docs/00_overview/ARCHITECTURE.md`: Menambahkan pointer `System design/` pada tabel BAB 3 dan diagram alur penulisan.
  - `PA/docs/modules/bab2/README.md`: Memperbarui seluruh referensi Gambar 2.1–2.8 ke `PA/docs/System design/`.
  - `PA/docs/modules/bab3/README.md`: Memperbarui seluruh referensi Gambar 3.1–3.11 ke `PA/docs/System design/`.
  - `Docs/02_reference/DATABASE_SCHEMA.md`: Memperbarui path referensi ERD visual ke `PA/docs/System design/`.
  - `PA/docs/System design/README.md`: Memperbarui perintah CLI ekspor/re-render Mermaid ke `PA/docs/System design`.
- Merapikan struktur folder `PA/docs/System design/` dengan memindahkan seluruh subfolder diagram (04–16) dari `draft/` ke root dan menghapus direktori `draft/`.
- Verifikasi otomatis: 0 occurrences `diagrams` tersisa di seluruh dokumen aktif (hanya tersimpan di histori log).
**File yang diubah:**
- `PA/docs/README.md`, `PA/docs/00_overview/ARCHITECTURE.md`, `PA/docs/modules/bab2/README.md`, `PA/docs/modules/bab3/README.md`, `Docs/02_reference/DATABASE_SCHEMA.md`, `PA/docs/System design/README.md`, `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Melanjutkan ke Step 3: Perumusan Model Data (ERD Dinamis) dan Aliran Data (DFD Level 0 & Level 1) langsung di `PA/docs/System design/`.

---

## [2026-10-10 13:46] Sentralisasi Folder PA/docs/System design/ sebagai Single Source of Truth & Penyesuaian Rules

**Status:** Selesai (Disepakati & Disinkronkan)
**Dikerjakan:**
- Mengubah nama folder sentral perancangan sistem menjadi `PA/docs/System design/` dan membuat symlink `PA/docs/diagrams -> System design` untuk kompatibilitas mundur.
- Menetapkan `PA/docs/System design/` sebagai satu-satunya pusat sumber kebenaran (*Single Source of Truth*) untuk desain sistem (Daftar Fitur F01–F17, 8 Alur BPMN, DFD, ERD, dan Arsitektur) guna mencegah fragmentasi dokumen dan multi-tafsir.
- Memperbarui aturan proyek `AGENTS.md` (Prinsip Dasar No. 6 dan tabel kewajiban pembaruan dokumen) agar setiap keputusan diskusi yang disetujui pengguna secara otomatis langsung dicatat ke `PA/docs/System design/` dan `DECISIONS.md` pada turn yang sama.
- Memperbarui pointer dan roadmap di `Docs/00_overview/STATE.md` serta `PA/docs/00_overview/STATE.md` (Step 1 dan Step 2 selesai 100%, siap lanjut ke Step 3 ERD & DFD).
**File yang diubah:**
- `AGENTS.md`, `Docs/00_overview/STATE.md`, `PA/docs/00_overview/STATE.md`, `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`, `PA/docs/00_overview/STATE.md`, `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Melanjutkan ke Step 3: Perumusan Model Data (ERD Dinamis) dan Aliran Data (DFD Level 0 Konteks & DFD Level 1 Dekomposisi) di `PA/docs/System design/`.

---

## [2026-10-10 13:35] Pembuatan Folder Terstruktur PA/docs/diagrams/BPMN/ untuk Seluruh 8 Alur (100% Coverage)

**Status:** Selesai (Terstruktur Lengkap 100%)
**Dikerjakan:**
- Membuat folder master `PA/docs/diagrams/BPMN/` dengan 8 subfolder alur per fitur:
  1. `01_alokasi_penempatan_hunian/` (`alur_alokasi_penempatan.mmd` + `README.md`)
  2. `02_penagihan_pembayaran/` (`alur_penagihan_pembayaran.mmd` + `README.md`)
  3. `03_laporan_kerusakan_fasilitas/` (`alur_laporan_kerusakan.mmd` + `README.md`)
  4. `04_pemeliharaan_rutin_berkala/` (`alur_pemeliharaan_rutin.mmd` + `README.md`)
  5. `05_pengeluaran_operasional/` (`alur_pengeluaran_operasional.mmd` + `README.md`)
  6. `06_pengawasan_buku_tamu/` (`alur_pengawasan_buku_tamu.mmd` + `README.md`)
  7. `07_pengaturan_hak_akses_dinamis/` (`alur_hak_akses_dinamis.mmd` + `README.md`)
  8. `08_pendataan_inventaris_aset/` (`alur_inventaris_aset.mmd` + `README.md`)
- Membuat katalog `PA/docs/diagrams/BPMN/README.md` dan sinkronisasi ke `PA/docs/diagrams/README.md`.
**File yang diubah:**
- `PA/docs/diagrams/BPMN/**` (17 file), `PA/docs/diagrams/README.md`, `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Lanjut ke Step 3: Pemodelan data (ERD) dan aliran data (DFD L0/L1).


---

## [2026-10-10 13:20] Step 2: Perancangan Alur Proses Bisnis & Payment Gatekeeper Dinamis

**Status:** Selesai (Disepakati & Dicatat)
**Dikerjakan:**
- Merumuskan alur proses bisnis terperinci (Flow 1–7) dengan pemisahan Core dan Optional.
- Menetapkan peranan modul Finance sebagai *Payment Barrier Gate* dan variasi kebijakan pemilihan kamar (`ADMIN_ASSIGN_ONLY`, `SELF_SERVICE_APPROVAL`, `SELF_SERVICE_INSTANT`).
- Memperbarui diagram di `PA/docs/diagrams/04_bpmn_reservasi_pembayaran/bpmn_reservasi_pembayaran.mmd` dan dokumen `PA/docs/modules/bab3/DESAIN_REWRITE_FASE1.md` (§7).
**File yang diubah:**
- `PA/docs/diagrams/04_bpmn_reservasi_pembayaran/bpmn_reservasi_pembayaran.mmd`, `PA/docs/modules/bab3/DESAIN_REWRITE_FASE1.md`, `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Lanjut ke Step 3: Pemodelan data (ERD) dan aliran data (DFD L0/L1).

---

## [2026-10-10 13:10] ADR-009: Penempatan MCP sebagai External AI Adapter Layer

**Status:** Selesai (Disepakati & Dicatat)
**Dikerjakan:**
- Menetapkan Model Context Protocol (MCP) sebagai **External AI Adapter Layer** yang berada di atas modul-modul bisnis.
- MCP tidak masuk ke dalam dokumen inti data/ERD operasional dan bersifat *read-only consumer* via Module Gateway.
- Mencatat ADR-009 di `Docs/03_logs/DECISIONS.md`.
**File yang diubah:**
- `Docs/03_logs/DECISIONS.md`, `Docs/00_overview/ARCHITECTURE.md`, `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Melanjutkan ke Step 2: Perancangan alur proses bisnis (Flow Diagram).

---

## [2026-10-10 13:05] ADR-008: Pemisahan Room vs Schedule & Decoupling Finance ke Modul Opsional

**Status:** Selesai (Disepakati & Dicatat)
**Dikerjakan:**
- Merumuskan keputusan arsitektur dinamis ADR-008 untuk mendukung skenario multi-properti (kost komersial, asrama, mes karyawan, pondok pesantren):
  1. Memisahkan Room Management (aset fisik & kapasitas) dari Occupancy & Schedule (alokasi dinamis orang & waktu huni).
  2. Menggeser Finance & Billing menjadi modul Opsional (toggleable), sehingga gedung non-komersial bisa mengelola hunian tanpa penagihan/uang.
  3. Mengadopsi Dynamic RBAC di modul User & Access Control (permission sets granular + kustom role dinamis).
  4. Menetapkan 5 Modul Core (User, Property, Room, Schedule, Dashboard) dan 5 Modul Opsional (Finance, Maintenance, Inventory, Guest, Notification).
- Mencatat ADR-008 di `Docs/03_logs/DECISIONS.md`.
**File yang diubah:**
- `Docs/03_logs/DECISIONS.md`, `Docs/00_overview/ARCHITECTURE.md`, `Docs/03_logs/PROGRESS_LOG.md`, `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Pemetaan detail kebutuhan fungsional Step 1 berbasis arsitektur dinamis baru.

---

## [2026-10-10 12:25] Penetapan roadmap perancangan rewrite: Kebutuhan -> Alur (Flow) -> ERD & DFD

**Status:** In Progress
**Dikerjakan:**
- Menyepakati 5 langkah sistematis perancangan sistem rewrite total (ADR-007):
  1. Step 1: Kaji kebutuhan & batasan fitur (F1–F12).
  2. Step 2: Rancang alur proses bisnis & happy path (Flowchart/BPMN).
  3. Step 3: Turunkan ke struktur data (ERD 13 tabel) & aliran data (DFD L0/L1).
  4. Step 4: Spesifikasi kontrak API REST & integrasi event-driven.
  5. Step 5: Scaffolding kode backend & pembaharuan naskah SDD BAB 3.
- Mengupdate STATE skripsi dan global log.
**File yang diubah:**
- `PA/docs/03_logs/PROGRESS_LOG.md`, `PA/docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Mulai Step 1: Diskusi dan verifikasi kebutuhan fitur dari awal bersama user.

---

## [2026-10-07 09:00] ADR-007 rewrite: fondasi desain 13 tabel di BAB 3

**Status:** Selesai (desain)
**Dikerjakan:**
- BAB 3 §3.3.1 (9 modul rewrite) + §3.6.2 (ERD bulanan 13 tabel) baru; bagian lama ditandai Arsip.
**File yang diubah:**
- `PA/docs/modules/bab3/README.md`
**Belum selesai / next steps:**
- Fase 1: dokumen kebutuhan + revisi total BAB 1–3

---

## [2026-10-04 13:00] Fix arah panah & padding tepi diagram Testing Pyramid

**Status:** Selesai (terverifikasi visual)
**Dikerjakan:**
- Perbaiki orientasi panah kiri/kanan (lurus ke atas/bawah), beri margin 60px di kedua sisi agar teks tidak terpotong, dan re-render PNG 2x via `svgexport`.
**File yang diubah:**
- `PA/docs/diagrams/14_testing_pyramid/**`

---

## [2026-10-04 12:45] Perbaikan geometri visual Testing Pyramid (eliminasi text overflow)

**Status:** Selesai (terverifikasi visual)
**Dikerjakan:**
- Memperbaiki proporsi trapesium puncak pada `testing_pyramid.svg` dan render ulang `testing_pyramid.png` 2x: teks subjudul, bullet point, dan badge kini berada rapi di dalam batas kontainer piramida dengan margin lega.
**File yang diubah:**
- `PA/docs/diagrams/14_testing_pyramid/**`

---

## [2026-10-04 12:30] Pembuatan ulang Testing Pyramid sejati berbasis SVG & PNG 2x

**Status:** Selesai (terverifikasi visual)
**Dikerjakan:**
- Membuat ulang diagram `14_testing_pyramid` menjadi bentuk piramida bertingkat sejati (SVG + PNG 2x) dengan 4 tier (Unit Base ≥80%, Contract, Tenant Integration, E2E) dan indikator biaya vs kecepatan; update naskah BAB 2 dan katalog diagram.
**File yang diubah:**
- `PA/docs/diagrams/14_testing_pyramid/**`, `PA/docs/diagrams/README.md`, `PA/docs/modules/bab2/README.md`

---

## [2026-10-04 12:15] Pembuatan skill global architecture-diagram-generator

**Status:** Selesai
**Dikerjakan:**
- Membuat skill baru `architecture-diagram-generator` di `~/.agents/skills/` berisi panduan pembuatan diagram arsitektur modern (C4 container, 3-tier component, MCP protocol pipeline, per-module ERD, CSS dark/light contrast fix, dan resep render 2x PNG).
**File yang diubah:**
- `/Users/allvvnt/.agents/skills/architecture-diagram-generator/SKILL.md` (baru)

---

## [2026-10-04 12:00] Penyelarasan Diagram MCP (16) dengan Format & Desain SVG Final

**Status:** Selesai (terverifikasi visual)
**Dikerjakan:**
- Membuat ulang diagram `16_cara_kerja_mcp_protokol` dalam format **SVG (`cara_kerja_mcp_protokol.svg`)** dan me-render ke **PNG (`cara_kerja_mcp_protokol.png`)** mengikuti standar desain arsitektur final (Pengguna -> AI Host [LLM & MCP Client] -> JSON-RPC -> MCP Server [Auth/Tenant, Registry, Handler] -> Module Gateway -> Modul Bisnis).
- Update naskah `PA/docs/modules/bab2/README.md` dan katalog diagram.
**File yang diubah:**
- `PA/docs/diagrams/16_cara_kerja_mcp_protokol/**`, `PA/docs/diagrams/README.md`, `PA/docs/modules/bab2/README.md`

---

## [2026-10-04 11:35] Diagram dasar protokol MCP (16) + teori fondasi §2.2.5

**Status:** Selesai (terverifikasi visual)
**Dikerjakan:**
- Diagram `16_cara_kerja_mcp_protokol` (Gambar 2.4) + sub-bab fondasi MCP di §2.2.5; renumber Gambar 2.5–2.8
**File yang diubah:**
- `PA/docs/diagrams/16_cara_kerja_mcp_protokol/`, `PA/docs/modules/bab2/README.md`, `PA/docs/diagrams/README.md`

---

## [2026-10-03 22:15] Lengkapi referensi Gambar di BAB 2–3 untuk semua 15 folder diagram

**Status:** Selesai (BAB 2: 2.1–2.7, BAB 3: 3.1–3.10 + 3.11a–3.11g)
**Dikerjakan:**
- Lengkapi Gambar yang belum dirujuk + renumber ERD ke 3.11a–g + perbaiki urutan Tabel 3.2/3.3
**File yang diubah:**
- `PA/docs/modules/bab2/README.md`, `PA/docs/modules/bab3/README.md`, `PA/docs/diagrams/README.md`, `PA/docs/00_overview/STATE.md`

---

## [2026-10-03 22:05] Update 5 ERD per-module pasca-migration

**Status:** Selesai (sintaks tervalidasi + spot-check visual)
**Dikerjakan:**
- 5 file `permodule/erd_*.html`: +BUILDINGS, +`building_id` (13 tabel domain), +kolom SSO di USERS, +MCP_TOOL_LOGS
**File yang diubah:**
- `PA/docs/diagrams/12_erd_multi_tenant_global/permodule/erd_*.html` (5 file)

---

## [2026-10-03 21:55] Update erd_full_database ke 41 tabel pasca-migration

**Status:** Selesai (terverifikasi visual)
**Dikerjakan:**
- `erd_full_database.mmd`/`.png`: +`BUILDINGS`, +`MCP_TOOL_LOGS`, +`building_id` (7 tabel), +kolom SSO di `USERS`, +10 relasi scopes-softref; render ulang

---

## [2026-10-03 21:50] Sinkronisasi docs pasca-migration (hapus klaim basi + katalog permodule)

**Status:** Selesai
**Dikerjakan:**
- Hapus 3 klaim "belum ada di kode" di BAB 3 §3.6; daftarkan 5 ERD per-cluster sebagai Gambar 3.6c–3.6g; betulkan 39 → 41 tabel
**File yang diubah:**
- `PA/docs/modules/bab3/README.md`, `PA/docs/diagrams/README.md`, `Docs/00_overview/STATE.md`, `PA/docs/00_overview/STATE.md`

---

## [2026-10-03 21:40] Eksekusi migration WAJIB skema DB (BAB 4 — implementasi target desain)

**Status:** Selesai (523 passed, 2 failed pre-existing)
**Dikerjakan:**
- 5 migration aditif: `buildings`, `building_id` (13 tabel) + `assigned_building_id`, `keycloak_id`+`auth_provider`, `mcp_tool_logs`, soft-ref 2 FK lintas-modul; `User` fillable +3; test suite hijau (minus 2 pre-existing)
**File yang diubah:**
- `Project/backend-wismaamalgorontalo/database/migrations/2026_10_03_00000*.php`, `Modules/Auth/Models/User.php`

---

## [2026-10-03 21:20] Teori pemisahan DB 3 level + matriks 12 modul ke 5 cluster ERD

**Status:** Selesai
**Dikerjakan:**
- BAB 2 §2.2.8: teori 3 tingkatan pemisahan DB (Physical, Schema-per-Module, Logical Schema Ownership)
- BAB 3 §3.6: Tabel 3.3 matriks 12 modul → 5 domain cluster + kamus data jadi §3.6.4
**File yang diubah:**
- `PA/docs/modules/bab2/README.md`, `PA/docs/modules/bab3/README.md`

---

## [2026-10-03 21:00] Fix judul tabel tak terbaca di 5 ERD per-module HTML

**Status:** Selesai (terverifikasi visual via screenshot browser)
**Dikerjakan:**
- Akar masalah: CSS boilerplate memaksa teks judul entitas putih di dark mode, header box krem → tak terbaca
- Fix: kunci warna judul `#2a2723` + bold di 5 file `permodule/erd_*.html`
**File yang diubah:**
- `PA/docs/diagrams/12_erd_multi_tenant_global/permodule/erd_*.html` (5 file)

---

## [2026-10-03 20:30] Audit skema aktual + ERD keseluruhan 39 tabel (Gambar 3.6a)

**Status:** Selesai
**Dikerjakan:**
- Audit migration aktual: 39 tabel final per modul + FK fisik + temuan (`building_id` belum ada di kode, kolom hantu, legacy Rental/Resident)
- ERD keseluruhan aktual `erd_full_database` (Gambar 3.6a FINAL) + ERD target multi-tenant (Gambar 3.6b konseptual); BAB 3 §3.6 direferensikan ke keduanya + tabel delta aktual-vs-target
**File yang diubah:**
- `PA/docs/diagrams/12_erd_multi_tenant_global/erd_full_database.mmd`/`.png`, `PA/docs/modules/bab3/README.md`
**Dokumen yang diupdate:**
- `Docs/02_reference/DATABASE_SCHEMA.md`, `PA/docs/00_overview/STATE.md`, `Docs/00_overview/STATE.md`

---

## [2026-10-03 13:20] Pindah component SVG ke folder 02 + adopsi 2 SVG final

**Status:** Selesai
**Dikerjakan:**
- Memindahkan `component_diagram_modular_monolith_3_tier.svg` dari `01_arsitektur_sistem_terpadu/` ke `02_hierarki_3_tier_modulith/`; referensi Gambar 2.2/3.2 + katalog + STATE diperbarui
**File yang diubah:**
- `PA/docs/diagrams/02_hierarki_3_tier_modulith/component_diagram_modular_monolith_3_tier.svg` (pindahan)
**Dokumen yang diupdate:**
- `PA/docs/diagrams/README.md`, `PA/docs/modules/bab2/README.md`, `PA/docs/modules/bab3/README.md`, `PA/docs/00_overview/STATE.md`, `Docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Kompilasi docx v0.1 (BAB 1–3) dengan embed 2 SVG final

---

## [2026-10-03 13:00] Adopsi 2 SVG final arsitektur sebagai diagram resmi docx

**Status:** Selesai
**Dikerjakan:**
- Menetapkan `c4_level2_container_wisma_amal.svg` + `component_diagram_modular_monolith_3_tier.svg` di `PA/docs/diagrams/01_arsitektur_sistem_terpadu/` sebagai diagram resmi (Gambar 2.1/2.2 & 3.1/3.2); `.mmd`/`.png` lama di folder itu disupersede
- Referensi Gambar resmi dimasukkan ke `PA/docs/modules/bab2/README.md` (§2.2.2) dan `PA/docs/modules/bab3/README.md` (§3.3); katalog `PA/docs/diagrams/README.md` baris 01 ditandai ✅ FINAL
**File yang diubah:**
- `PA/docs/diagrams/README.md`, `PA/docs/modules/bab2/README.md`, `PA/docs/modules/bab3/README.md`
**Dokumen yang diupdate:**
- `PA/docs/00_overview/STATE.md`, `Docs/00_overview/STATE.md`, `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Kompilasi docx v0.1 (BAB 1–3) dengan embed 2 SVG final

---

## [2026-10-03 12:15] Integrasi Single Sign-On (SSO) Keycloak OIDC ke Seluruh Naskah & Diagram

**Status:** Selesai (ADR-006 + 15 Diagram MMD/PNG + Pembaruan BAB 1, 2, 3)
**Dikerjakan:**
- **Pencatatan ADR-006:** Merekam keputusan arsitektur *Single Sign-On (SSO) IAM Berbasis Keycloak OpenID Connect (OIDC)* di `Docs/03_logs/DECISIONS.md`.
- **Pembaruan BAB 1:** Menambahkan analisis gap otentikasi lama, pilar Federated Identity Keycloak SSO, butir rumusan masalah ke-6, tujuan ke-6, dan batasan teknis OIDC.
- **Pembaruan BAB 2:** Menambahkan sub-bab teori `2.2.6 Single Sign-On (SSO), OpenID Connect (OIDC), dan Arsitektur Keycloak IAM` (protokol OIDC/OAuth 2.0, realm, token exchange, stateless verification via JWKS `/certs`, JIT User Provisioning, dan identity brokering).
- **Pembaruan BAB 3:** Memperbarui arsitektur sistem Clean-Modulith + SSO, kamus basis data (tabel `users` dengan `keycloak_id` dan `auth_provider`), spesifikasi API, dan skenario pengujian.
- **Diagram Sequence SSO:** Membuat file `PA/docs/diagrams/15_sequence_sso_keycloak/sequence_sso_keycloak.mmd` dan me-render hasil `sequence_sso_keycloak.png` via `@mermaid-js/mermaid-cli`.
- **Pembaruan Katalog & State:** Memperbarui `PA/docs/diagrams/README.md`, `Docs/00_overview/ARCHITECTURE.md`, `Docs/00_overview/STATE.md`, dan `PA/docs/00_overview/STATE.md` (progress PA naik ke 80%).
**File yang diubah:**
- `Docs/03_logs/DECISIONS.md`, `PA/docs/modules/bab1/README.md`, `PA/docs/modules/bab2/README.md`, `PA/docs/modules/bab3/README.md`
- `PA/docs/diagrams/15_sequence_sso_keycloak/**`, `PA/docs/diagrams/README.md`
- `Docs/00_overview/ARCHITECTURE.md`, `Docs/00_overview/STATE.md`, `PA/docs/00_overview/STATE.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`, `Docs/03_logs/PROGRESS_LOG.md`

---

## [2026-10-03 11:45] Pembuatan & Rendering 14 Diagram Resmi PA ke Subfolder Terpisah

**Status:** Selesai (14 Diagram Mermaid .mmd + 14 Gambar .png)
**Dikerjakan:**
- Membuat 14 subfolder terstruktur di `PA/docs/diagrams/`:
  1. `01_arsitektur_sistem_terpadu` (Clean-Modulith + MCP AI + Multi-Tenant)
  2. `02_hierarki_3_tier_modulith` (Infrastruktur, Core, Business Boundaries Deptrac)
  3. `03_clean_architecture_frontend` (Presentation BLoC, Domain, Data Layer Single Codebase)
  4. `04_bpmn_reservasi_pembayaran` (BPMN 2.0 Reservasi, Schedule Lock, Midtrans)
  5. `05_bpmn_komplain_pemeliharaan` (BPMN 2.0 Tiket Kerusakan & Penguncian Jadwal)
  6. `06_bpmn_konsultasi_ai_mcp` (BPMN 2.0 Konsultasi AI via Protokol MCP)
  7. `07_use_case_global` (Diagram Use Case 3 Aktor + MCP AI System)
  8. `08_dfd_level_0_context` (Diagram Konteks Sistem SIM Wisma)
  9. `09_dfd_level_1_dekomposisi` (DFD Level 1: 6 Proses & 9 Data Store)
  10. `10_sequence_reservasi_event_driven` (Sequence Pessimistic Lock, Event Bus, Midtrans)
  11. `11_sequence_mcp_ai_tool_call` (Sequence Tool-Use AI, Tenant Guardrail, Grounding)
  12. `12_erd_multi_tenant_global` (ERD Relasi Multi-Gedung berbasis `buildings`)
  13. `13_feature_toggle_architecture` (Mekanisme runtime Module Discovery & Gate)
  14. `14_testing_pyramid` (Piramida Pengujian: Unit, Contract, Tenant, Integration)
- Me-render seluruh 14 file `.mmd` menjadi gambar resolusi tinggi `.png` via `@mermaid-js/mermaid-cli`.
- Membersihkan artefak diagram lama di root `PA/docs/diagrams/` dan memperbarui `PA/docs/diagrams/README.md` sebagai katalog indeks resmi.
**File yang diubah:**
- `PA/docs/diagrams/**` (14 subfolder: `.mmd` dan `.png`)
- `PA/docs/diagrams/README.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/03_logs/PROGRESS_LOG.md`
**Dokumen yang diupdate:**
- Seluruh katalog diagram dan log federasi.

---

## [2026-10-03 11:15] Rekonstruksi & Transformasi Penuh Naskah BAB 1, 2, 3 ke Dokumen Resmi

**Status:** Selesai (Naskah BAB 1-3 Lengkap ~9.500 kata)
**Dikerjakan:**
- **BAB 1 PENDAHULUAN (`PA/docs/modules/bab1/README.md`):** Ditulis ulang penuh (~2.800 kata) mencakup urgensi digitalisasi & profil empiris Wisma Amal, dekonstruksi mendalam 4 proposal previous work (tabel komparatif & 7 gap utama), justifikasi ilmiah 5 pilar refaktorisasi, 6 butir rumusan masalah dengan narasi pengantar, 6 butir tujuan koheren, batasan masalah berjustifikasi teknis, manfaat 3 stakeholder, dan sistematika penulisan.
- **BAB 2 KAJIAN PUSTAKA (`PA/docs/modules/bab2/README.md`):** Ditulis ulang penuh (~3.500 kata) mencakup deskripsi permasalahan empiris/teknis, 10 sub-bab teori penunjang mendalam (SIM Properti, 3-Tier Modulith Event-Driven & Gateway, Standar I/O REST Envelope & DTO, Multi-Tenancy Row-Level Scoping, MCP AI Tools & Deterministic Grounding, Clean Architecture Flutter, Basis Data MySQL ACID/MVCC, Midtrans Production Hardening, Testing Pyramid, Living Docs), analisis kritis 14 penelitian terkait (Tabel 2.3 komprehensif), dan sintesis gap statement.
- **BAB 3 METODOLOGI & PERANCANGAN SISTEM (`PA/docs/modules/bab3/README.md`):** Ditulis ulang penuh sebagai Software Design Document komprehensif (~3.200 kata) mencakup deskripsi solusi 5 pilar, metodologi Scrum 4 sprint (114 Story Points) + spesifikasi User Story format Gherkin, diagram blok Clean-Modulith + MCP, pemodelan proses bisnis BPMN (4 alur), Diagram Use Case Global + 4 Use Case Specifications lengkap, DFD L0 & L1, ERD Multi-Tenant + Kamus Data Basis Data lengkap (5 tabel terinci: `buildings`, `rooms`, `schedules`, `invoices`, `mcp_tool_logs`), spesifikasi antarmuka UI/UX (Web Owner Switcher & Chatbot AI, Admin, Penghuni), JSON Schema 4 tool MCP, format response envelope REST API, dan matriks 20 skenario pengujian verifikatif.
- **Pembaruan Dokumen State:** `Docs/00_overview/STATE.md` dan `PA/docs/00_overview/STATE.md` diperbarui (progress PA naik ke 75%).
**File yang diubah:**
- `PA/docs/modules/bab1/README.md`
- `PA/docs/modules/bab2/README.md`
- `PA/docs/modules/bab3/README.md`
- `PA/docs/00_overview/STATE.md`
- `Docs/00_overview/STATE.md`
- `PA/docs/03_logs/PROGRESS_LOG.md`
- `Docs/03_logs/PROGRESS_LOG.md`
**Dokumen yang diupdate:**
- Seluruh modul naskah BAB 1-3 dan log federasi.
**Belum selesai / next steps:**
- Persiapan kompilasi dokumen `docx v0.1` (BAB 1–3) untuk bimbingan dosen.

---

## [2026-10-03 10:30] Ekspansi Mendalam Teori Penunjang BAB 2 (2.2.1 - 2.2.10)

**Status:** Selesai
**Dikerjakan:**
- Memperluas secara komprehensif Bab 2.2 Teori Penunjang (dari ~240 baris menjadi 563 baris) mencakup 10 sub-bab teoritis lengkap:
  1. SIM & Digitalisasi Properti Hunian (4 dimensi fungsional & eliminasi human-error).
  2. Evolusi Arsitektur Monolith vs Microservices vs Modulith (DDD, 3-tier hierarchy, event bus write vs gateway read).
  3. Standarisasi Kontrak REST API, Format Envelope JSON, Layered FormRequest Validation, DTO, Living Documentation.
  4. Arsitektur Multi-Tenancy (Row-Level Scoping `building_id`, Global Scope Eloquent, Tenant-Aware RBAC).
  5. Model Context Protocol (MCP) & Built-in AI Assistance (JSON-RPC tools, grounding anti-halusinasi, audit log).
  6. Clean Architecture di Frontend Flutter (The Dependency Rule 3 layer, BLoC pattern, GetIt DI, Single Codebase).
  7. Basis Data Relasional MySQL (ACID, MVCC Pessimistic Locking pencegah double booking, Composite Indexing).
  8. Integrasi Payment Gateway Midtrans Production Patterns (Idempotency Key, SHA-512 Signature, Webhook FSM).
  9. Strategi Pengujian Berlapis (Piramida Pengujian: Unit, API Contract, Tenant Isolation, Integration).
  10. Living Documentation & Architecture Decision Records (ADR).
**File yang diubah:**
- `PA/docs/modules/bab2/README.md`
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`
**Belum selesai / next steps:**
- Render diagram visual (ERD multi-tenant, BPMN, Sequence MCP tool-use) untuk lampiran/insert docx.

---

## [2026-10-03 10:00] Penyelarasan Naskah PA BAB 1, 2, 3 dengan 5 Pilar Konseptual

**Status:** Selesai
**Dikerjakan:**
- Mengadopsi 5 pilar konseptual (Standar I/O, Multi-Tenant Gedung, MCP AI Assistant, Modular Monolith Event-Driven & Module Gateway, Clean Architecture Frontend) ke dalam draf naskah.
- Update `PA/docs/modules/bab1/README.md`: penajaman gap previous work, 5 pilar posisi PA, rumusan masalah, tujuan, batasan (row-level multi-tenancy & read-only MCP), dan manfaat.
- Update `PA/docs/modules/bab2/README.md`: pengayaan teori (Modulith 3-tier, Multi-Tenancy, MCP & LLM Tool-Use, Kontrak REST JSON, Clean Architecture FE, Database Indexing, Midtrans Hardening) dan gap statement.
- Update `PA/docs/modules/bab3/README.md`: desain Clean-Modulith + MCP, alur AI tool execution, kontrak JSON envelope baku, ERD multi-gedung, skenario pengujian komprehensif.
- Sinkronisasi `PA/docs/00_overview/STATE.md`.
**File yang diubah:**
- `PA/docs/modules/bab1/README.md`, `PA/docs/modules/bab2/README.md`, `PA/docs/modules/bab3/README.md`, `PA/docs/00_overview/STATE.md`
**Dokumen yang diupdate:**
- `PA/docs/03_logs/PROGRESS_LOG.md`, `PA/docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Render diagram pendukung BAB 3 (BPMN, DFD, Sequence MCP tool-use, ERD v2).
**Catatan/masalah:**
- Judul skripsi tetap dipertahankan.

---

## [2025-09-20 04:30] BAB 2 Draft Penuh selesai — Teori + Narasi Tabel 2.3 (14 baris) + Gap Statement

**Status:** Selesai
**Dikerjakan:**
- Tulis `PA/docs/modules/bab2/README.md` draft penuh: 2.1 Deskripsi Permasalahan, 2.2 Teori Penunjang (9 sub-bab dengan sitasi [1]-[22]), 2.3 Penelitian Terkait (narasi 14 baris dengan positioning eksplisit per baris), 2.4 Gap Statement (5 gap utama)
- Sitasi IEEE numeric [1]-[22] dari DAFTAR_PUSTAKA.md
- Coverage: SIM, Modulith/DDD, Clean Arch, Laravel Modular, Flutter Clean Arch, MySQL, Midtrans, Testing, Living Docs — semua dengan jurnal 2022-2026
- Tabel 2.3: 14 baris narasi (9 jurnal terkait + 4 previous work + PA kita) dengan positioning eksplisit
**File yang diubah:**
- `PA/docs/modules/bab2/README.md`
**Dokumen yang diupdate:**
- `PA/docs/modules/bab2/README.md`, `PA/docs/00_overview/STATE.md`
**Belum selesai / next steps:**
- Outline BAB 3 detail (diagram BPMN/DFD/Activity/ERD + trace mapping Project/ + mockup + skenario)
- Generate docx v0.1 (BAB1-3) untuk review dosen
**Catatan/masalah:**
- BAB 2 ~4,000 kata, sitasi konsisten [1]-[22], siap review dosen.

---

## [2025-09-20 03:30] BAB 1 Draft Penuh selesai — Previous Work Analysis + Gap + Proposal Baru

**Status:** Selesai
**Dikerjakan:**
- Tulis BAB 1 draft penuh: 1.1 Latar Belakang (3 bagian), 1.2 Rumusan Masalah (5 butir), 1.3 Tujuan (5 butir), 1.4 Batasan, 1.5 Manfaat, 1.6 Sistematika
- Sitasi IEEE numeric [1]-[19] dari DAFTAR_PUSTAKA
- Analisis previous work: tabel 4 proposal + 5 gap eksplisit (fragmentasi, arsitektur inkonsisten, test lemah, web hilang, payment sandbox)
- Posisi PA: 5 perbaikan sistematik (Clean Arch konsisten, Interface-based, Test ≥80%, Web Dashboard, Midtrans production)
**Belum selesai / next steps:**
- Draft BAB 2 penuh (teori 2.2 + narasi tabel 2.3 + gap statement 2.4)
- Outline BAB 3 detail (diagram + trace mapping Project/)
**Catatan/masalah:**
- BAB 1 ~2,500 kata, siap review dosen.

---

## [2025-09-20 02:15] Literature Review Sprint selesai — TABEL_JURNAL 15 jurnal + DAFTAR_PUSTAKA 22 entry

**Status:** Selesai
**Dikerjakan:**
- Search jurnal 2022-2026 via Semantic Scholar + SINTA/Garuda + Web + Midtrans docs
- Isi `TABEL_JURNAL.md`: 15 jurnal terpilih (5 modulith, 4 Flutter Clean Arch, 6 kost Indonesia + Midtrans)
- Update `DAFTAR_PUSTAKA.md`: 22 entry IEEE numeric urut kemunculan BAB1→BAB5 (include previous work [23]-[30])
- Gap statement diperbarui: 5 gap utama
**Belum selesai / next steps:**
- Draft BAB 1 penuh (previous work analysis + gap + proposal baru)
- Draft BAB 2 penuh (teori + 12 penelitian terkait + tabel perbandingan + gap)
- Outline BAB 3 detail (diagram + trace mapping Project/)
**Catatan/masalah:**
- Semua jurnal punya DOI/URL verifikabel.

---

## [2025-09-20 01:15] Koreksi: old-files = referensi previous work, PA progress 0%

**Status:** Selesai (koreksi STATE)
**Dikerjakan:**
- Update STATE: **PA progress 0%** — 4 PDF di `old-files/` adalah **REFERENSI previous work** (4 proposal mahasiswa lain), bukan kerjaan kita
- PA naskah baru: BAB 1 = analisis previous work (state, gap, kesalahan), BAB 2 = teori + kritik previous, BAB 3 = desain sistem perbaikan
- Target minggu ini: Literature Review Sprint → BAB 1-3 draft
**Belum selesai / next steps:**
- Search jurnal 2022-2026 → isi `TABEL_JURNAL.md` 15-20 jurnal
- Draft BAB 1 (previous work analysis + gap + proposal baru)
- Draft BAB 2 (teori + related work + kritik previous)
- Outline BAB 3 (desain sistem baru)
**Catatan/masalah:**
- Jangan copy-paste 4 proposal jadi BAB 1-3 kita — itu previous work, bukan kerjaan kita

---

## [2025-09-19 23:40] Init PA/docs federated

**Status:** Selesai
**Dikerjakan:**
- Buat struktur PA/docs: 00_overview, 01_guides, 02_reference, 03_logs, modules/bab1-5
- Extract baseline penulisan dari 4 PDF proposal → PANDUAN_PENULISAN + TEMPLATE_BASELINE + STACK
- Buat DAFTAR_PUSTAKA awal (8 entry dari proposal) + TABEL_JURNAL (4 terkait + gap) + ERD_GLOBAL + SKILL_BLOCKERS
**File yang diubah:**
- `PA/docs/**` (15 file baru)
**Belum selesai / next steps:**
- Search jurnal baru 2022-2026 untuk TABEL_JURNAL baris 5-15
- Draft modules/bab1-5 (masih kosong)
**Catatan/masalah:**
- Sitasi proposal sebagian belum ada DOI — tandai [NEEDS VERIFY]

---
