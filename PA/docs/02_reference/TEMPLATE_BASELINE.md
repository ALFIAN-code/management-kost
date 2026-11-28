# Template Baseline — Template Resmi LaTeX PA PENS (`PA/latex/`)

> Acuan format dokumen resmi berbasis repository **`jhiven/buku-pa-pens-latex`** yang telah dikonfigurasi di `PA/latex/`. Menggantikan alur baseline Word/Pandoc lama.

**Terakhir diupdate:** 2026-11-28
**Sumber:** Template `buku-pa-pens-latex` + sinkronisasi `PA/master/Naskah Proyek Akhir 1.0.pdf`

## Kertas & Layout (Diatur di `PA/latex/config/` & `formats/`)

| Elemen | Nilai | Lokasi Konfigurasi |
|---|---|---|
| Kertas | A4 (`a4paper`) | `formats/format_*.tex` |
| Font body & tabel | Times (`mathptmx`) 12pt body, 11pt (`\small`) isi tabel | `config/packages.tex`, `config/fonts.tex`, `config/formatting.tex` |
| Spasi baris | 1.5 (`\setstretch{1.5}`), spasi 1 di dalam `tblr`/`longtblr` | `config/formatting.tex` |
| Heading BAB & Sub-bab | `BAB I PENDAHULUAN`, `1.1 SUB-BAB`, `secnumdepth=2` | `config/formatting.tex` |
| Nomor halaman | Romawi kecil (prelim), Arab (isi bab) | `main_proposal.tex`, `main_buku.tex` |
| Tabel terpotong | `longtblr` otomatis mengulang caption yang sama via `\DefTblrTemplate{capcont}{default}{\UseTblrTemplate{caption}{default}}` | `config/formatting.tex` |

## Identitas & Target Build (`PA/latex/Makefile`)

- Variabel identitas (Nama, NRP, Judul PA, Pembimbing 1–2, Penguji 1–2, Prodi, Departemen) berada di `PA/latex/config/variables.tex`.
- Penamaan file output memakai versi incremental otomatis (`_v1.0`, `_v1.1`, `_v1.2`, ...):
  - `make proposal-v2` → `output/proposal_v2/Proposal_PA_V2_<Nama>_<NRP>_v1.x.pdf`
  - `make progres-v2` → `output/progres_v2/Progres_PA_V2_<Nama>_<NRP>_v1.x.pdf`
  - `make buku` → `output/buku/Buku_PA_<Nama>_<NRP>_v1.x.pdf`
  - `make digilib` → `output/digilib/Buku_PA_Digilib_<Nama>_<NRP>_v1.x.pdf`
  - `make review-pdf` → `output/review/Review_Proposal_PA_V2_<Nama>_<NRP>_v1.x.pdf` (highlight berwarna per penguji via `scripts/build_review_pdf.py` tanpa mengubah `chapters/bab*.tex` asli)
  - `make docx` → `output/docx/Naskah_PA_<Nama>_<NRP>_v1.x.docx` (konversi langsung dari PDF LaTeX via `pdf2docx` di `PA/latex/.venv/`)

## Verifikasi Sebelum Rilis

```bash
cd /Users/allvvnt/alfianSpace/Kampus/PA-Management-kost/PA/latex
make clean && make proposal-v2
grep -E "Undefined|Multiply defined|Warning:|Error:" build/main_proposal_v2.log
```
