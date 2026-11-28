# Arsitektur Naskah — PA Manajemen Kost

**Terakhir diupdate:** 2026-11-28
**Aturan tulis:** lihat `01_guides/PANDUAN_PENULISAN.md` + `02_reference/TEMPLATE_BASELINE.md` + template resmi `PA/latex/` (`jhiven/buku-pa-pens-latex`)

## Overview

Naskah Proyek Akhir Teknik Informatika PENS — **Arsitektur Modular Monolithic Berbasis Event-Driven untuk Sistem Informasi Manajemen Rumah Kost Terintegrasi** (Studi Kasus: Wisma Amal Gorontalo). Terdiri dari 5 BAB + front matter + daftar pustaka + lampiran, menggunakan **`PA/latex/` sebagai satu-satunya Source of Truth naskah aktif** (`Proposal PA`, `Progres PA`, `Buku PA`, `Digilib`, `Review PDF`, dan `DOCX`).

## Struktur Naskah (LaTeX — Single Source of Truth Aktif)

```
PA/latex/
├── config/                  # variables.tex, packages.tex, fonts.tex, formatting.tex, toggles.tex
├── formats/                 # Layout Proposal, Progres, Buku PA, Cover, Pengesahan
├── pages/                   # Abstrak, Abstract, Kata Pengantar, Orisinalitas, Hak Cipta, Biodata, Lampiran
├── chapters/                # bab1.tex – bab5.tex (BAB 1–3 penuh, BAB 4–5 kerangka)
├── refs/references.bib      # 28 entri BibTeX (IEEEtranN.bst)
├── assets/diagrams/         # 30 diagram PNG dari PA/docs/System design/
├── scripts/                 # figures_to_images.py, export_docx.py (pdf2docx), build_review_pdf.py
└── Makefile                 # make proposal-v2 | progres-v2 | review-pdf | docx | buku | digilib
```

## Daftar BAB (Index — Source of Truth LaTeX)

| BAB | Judul | Isi | Dokumen LaTeX (SoT) | Status |
|---|---|---|---|---|
| 1 | Pendahuluan | Latar belakang, 5 rumusan, batasan, 5 tujuan sinkron 1-ke-1, manfaat (numbering), sistematika, 10 modul (4 Core + 6 Opsional termasuk AI) | [bab1.tex](./../../latex/chapters/bab1.tex) | Lengkap (Proposal/Buku) |
| 2 | Kajian Pustaka | Deskripsi sistem lama (`2.1`, ERD 34 tabel + Tabel 2.2), teori penunjang (`2.2`), penelitian terkait (`2.3` numbering) | [bab2.tex](./../../latex/chapters/bab2.tex) | Lengkap (10 gambar, Tabel 2.1–2.3) |
| 3 | Desain Sistem | 7 sub-bab (`3.1` Rancangan Penelitian s.d. `3.7` Timeline), arsitektur 10 modul (`O6 AI/MCP`), 9 BPMN, Use Case, DFD L0–L1 (3 bagian), ERD 21 tabel, evaluasi 5 aspek + Flowchart | [bab3.tex](./../../latex/chapters/bab3.tex) + [System design/](../System%20design/) | Lengkap (20 gambar, Tabel 3.1–3.7) |
| 4 | Eksperimen & Analisis | Implementasi + pengujian 5 aspek evaluasi + analisis ketercapaian | [bab4.tex](./../../latex/chapters/bab4.tex) | Kerangka siap isi |
| 5 | Penutup | Kesimpulan + saran | [bab5.tex](./../../latex/chapters/bab5.tex) | Kerangka siap isi |

## Alur Penulisan

```mermaid
flowchart LR
  Jurnal[references.bib / TABEL_JURNAL] --> BAB1[bab1.tex: latar belakang + 5 rumusan]
  Jurnal --> BAB2[bab2.tex: sistem lama + teori + terkait]
  Kode[Project/ Modules] --> BAB3[bab3.tex: desain trace kode]
  Desain[PA/docs/System design/ -> PA/latex/assets/diagrams/] --> BAB3
  BAB3 --> BAB4[bab4.tex: uji 5 aspek + analisis]
  BAB4 --> BAB5[bab5.tex: simpulan]
```

## Catatan untuk AI

- **Single Source of Truth Naskah PA:** `PA/latex/` (`chapters/bab*.tex`, `refs/references.bib`, `config/variables.tex`) adalah **satu-satunya sumber kebenaran naskah PA**. Draf Markdown lama sudah diarsipkan ke `PA/old-files/archive-markdown-modules/` (*read-only*, jangan diedit atau dijadikan acuan utama).
- **Single Source of Truth Desain Sistem:** Seluruh perancangan sistem terpusat di `PA/docs/System design/` (Daftar Fitur F01–F17, `02-BPMN/`, Use Case, DFD L0/L1, ERD 21 tabel, Flowchart Evaluasi, Arsitektur). Diagram `.png` hasil ekspor via `PA/latex/scripts/figures_to_images.py --render` disalin ke `PA/latex/assets/diagrams/`.
- Setiap paragraf yang mengklaim fitur/implementasi tetap wajib memiliki jejak kode `(Project/...)` atau sitasi `\cite{...}`.
- Jangan campur gaya proposal lama; ikuti satu sistem terintegrasi di `Docs/00_overview/ARCHITECTURE.md` dan protokol revisi naskah di `AGENTS.md`.
