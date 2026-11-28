# System Design — Sumber Kebenaran Tunggal (Single Source of Truth)

> Folder ini adalah **pusat kebenaran tunggal (*Single Source of Truth*)** untuk seluruh spesifikasi desain sistem, daftar fitur, alur proses bisnis (BPMN), diagram aliran data (DFD), model data (ERD), dan arsitektur sistem PA-Management-kost.
> 
> **Aturan Wajib:** Seluruh hasil perancangan dan keputusan yang disepakati bersama user **WAJIB langsung dicatat dan diperbarui secara otomatis di folder ini pada sesi yang sama**, untuk mencegah fragmentasi dokumen dan multi-tafsir.

---

## 1. Dokumen Inti Perancangan Sistem (Current Single Source of Truth)

1. **[Daftar Kebutuhan & Fitur Resmi (F01–F17)](DAFTAR_FITUR.md):**
   * Spesifikasi 17 fitur terperinci yang membagi sistem menjadi **4 Modul Core (`M1–M4` + tampilan `Occupancy Dashboard`)** dan **6 Modul Opsional Plug & Play (`O1–O6`, termasuk `AI / MCP Assistant`)**.
2. **[Arsitektur Sistem (`01-Gambaran-umum/`)](01-Gambaran-umum/01_arsitektur_keseluruhan/arsitektur_terpadu.html):**
   * `01_arsitektur_keseluruhan/arsitektur_terpadu.{html,svg,png}` — Arsitektur terpadu 4 lapis.
   * `02_arsitektur_backend/arsitektur_backend_modulith.{html,svg,png}` — Dekomposisi Modular Monolith NestJS (`21 tabel domain`, *Module Gateway*, adaptor keluar).
   * `03_arsitektur_frontend/c4_level3_flutter_clean_architecture.{svg,png}` — *Clean Architecture* Flutter Web.
3. **[Koleksi 10 Alur Proses Bisnis Lengkap (`02-BPMN/`)](02-BPMN/README.md):**
   * Alur proses bisnis kolaboratif BPMN 2.0 (`HTML/SVG/PNG 2x`) per fitur:
     - `01_alokasi_penempatan_hunian/` (Core: Alokasi, Kuota, Booking Policy)
     - `02_penagihan_pembayaran/` (Opsional: Tagihan, SNAP Midtrans, Denda)
     - `03_laporan_kerusakan_fasilitas/` (Opsional: Tiket Aduan Kerusakan)
     - `04_pemeliharaan_rutin_berkala/` (Opsional: Agenda Servis Preventif H-7)
     - `05_pengeluaran_operasional/` (Opsional: Kas Keluar Riil & Nota)
     - `06_pengawasan_buku_tamu/` (Opsional: Check-in/out Tamu & Biaya Inap)
     - `07_pengaturan_hak_akses_dinamis/` (Core: Dynamic RBAC & Role Builder)
     - `08_pendataan_inventaris_aset/` (Opsional: Pendataan & Audit Fisik)
     - `09_konsultasi_ai_mcp/` (Modul Opsional AI: Asisten AI & Konteks Data *Read-Only*)
     - `10_pembatalan_sewa_dan_refund/` (Acuan *Development* ADR-013: Pemesanan DP *Two-Phase Invoicing* & Refund Semi-Manual)
4. **[Diagram Aliran Data Sistem (`03-DFD/`)](03-DFD/README.md):**
   * Diagram Konteks Level 0 (`dfd_level_0_context.*`) dan Diagram Dekomposisi Fungsional Level 1 (`dfd_level_1_dekomposisi.html` sebagai sumber `?part=1|2|3` beserta ekspor `dfd_level_1_part1..3.{svg,png}`) membagi 10 proses domain dan 13 data store terisolasi.
5. **[Model Data Terpadu (`04-ERD/`)](04-ERD/erd_sistem_dinamis.html):**
   * Diagram Entity-Relationship terpadu **21 tabel domain** (`erd_sistem_dinamis.{html,svg,png}`) dengan nol *Foreign Key* fisik lintas modul (*soft-reference*) serta Diagram Klasifikasi Modul (`diagram_klasifikasi_modul.{html,svg,png}`).
6. **[UML 2.5 Use Case Diagram (`05-Use-Case/`)](05-Use-Case/README.md):**
   * Pemodelan batasan fungsionalitas aktor manusia dan sistem eksternal (`use_case_global.{html,svg,png}`).
7. **[Diagram Teori Penunjang BAB 2 (`06-Teori-Penunjang/`)](06-Teori-Penunjang/README.md):**
   * 6 diagram aktif penunjang kajian pustaka BAB 2: `gambar_2_3_nestjs_modul_di`, `gambar_2_4_bloc_flow`, `gambar_2_8_row_level_scoping`, `gambar_2_9_oidc_jwks`, `gambar_2_11_midtrans_webhook`, dan `gambar_2_14_mcp`.
8. **[Rancangan Evaluasi (`07-Evaluasi/`)](07-Evaluasi/flowchart_evaluasi.html):**
   * `flowchart_evaluasi.{html,svg,png}` — Alur evaluasi 5 aspek teknis (fungsional, modularitas 10 modul, *multi-tenant*, idempotensi Midtrans, dan akurasi/*read-only* Modul AI).
9. **[Artefak Sistem Lama (`08-design-lama/`)](08-design-lama/erd_sistem_lama.html):**
   * `desain_sistem-1. Arsitektur Keseluruhan.drawio.png` dan `erd_sistem_lama.{html,svg,png}` (audit **34 tabel domain & RBAC** sistem lama sebelum *rewrite*).

---

## 2. Arsip Draft & Artefak Tidak Terpakai

Seluruh draft rancangan sebelum rewrite (`draft/`), ERD 13 tabel lama (`erd_13_tabel.*`), mockup lama (`07-Mockup-UI/`), `DAFTAR_KEBUTUHAN_DIAGRAM.md`, `gambar_2_13_piramida_pengujian.*`, `erd_fix_2.drawio.png`, serta file `.mmd` lama BPMN telah dipindahkan ke **`PA/old-files/archive-system-design-drafts/`** agar folder aktif bersih untuk fase *development*.

---

## 3. Petunjuk Re-render Diagram HTML

Jika Anda mengubah salah satu file `.html` diagram, render ulang seluruh `.svg`/`.png` dan salin ke `PA/latex/assets/diagrams/` dengan:

```bash
python3 PA/latex/scripts/figures_to_images.py --render
```
