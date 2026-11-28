# Panduan Penulisan PA — Teknik Informatika PENS

> Aturan resmi penulisan naskah PA. **Single Source of Truth naskah:** `PA/latex/` (`chapters/bab1.tex`–`bab5.tex`, `refs/references.bib`, `config/variables.tex`).

**Terakhir diupdate:** 2026-11-28

## 1. Struktur Front Matter & Identitas

1. Identitas diatur terpusat di `PA/latex/config/variables.tex`: judul **Arsitektur Modular Monolithic Berbasis Event-Driven untuk Sistem Informasi Manajemen Rumah Kost Terintegrasi**, nama & NRP mahasiswa, pembimbing 1 & 2 (beserta NIP), prodi (`Teknik Informatika`), departemen (`Departemen Teknik Informatika dan Komputer`), PENS, tahun.
2. Daftar Isi, Daftar Gambar, Daftar Tabel, dan nomor halaman romawi/arab dibangkitkan otomatis oleh `PA/latex/`.

## 2. Gaya Bahasa & Format Penulisan

- Bahasa Indonesia formal, kalimat pasif untuk prosedur ("dilakukan", "dirancang"), aktif untuk tujuan ("bertujuan").
- Konsisten: `penghuni` (bukan penyewa berganti-ganti), `pengelola` vs `pemilik`, `kamar` (bukan room di narasi).
- Hindari typo khas proposal (`permaslahan`, `manajamen`, `peginap`, `Bussiness`) dan cek log kompilasi setelah edit.
- **Gunakan *numbering* (`\begin{enumerate}`) untuk daftar** — hindari *bullets* (`\begin{itemize}`) sesuai arahan dosen penguji.
- Setiap klaim masalah di BAB 1 wajib didukung sitasi `\cite{...}` atau hasil audit sistem lama (34 tabel domain / 4 proyek akhir terpisah).
- Rumusan Masalah (`1.2`) dan Tujuan (`1.4`) harus ringkas dan sinkron **1-ke-1** (5 poin terukur yang diuji di Bab 4).

## 3. Sitasi Numeric (`IEEEtranN.bst`)

- Format inline numeric (`~\cite{key}`) berurutan kemunculan pertama di body. Sitasi pertama di BAB 1 harus `[1]` (`tjahjanto2025`).
- Sumber referensi tunggal: **`PA/latex/refs/references.bib`** (format IEEE via `IEEEtranN.bst`; DOI ditaruh di field `note`, entri tanpa penulis memakai field `key` agar kompatibel dengan `natbib`).
- Setiap entry wajib punya DOI/URL verifikabel. Dilarang sitasi halusinasi — cek via Semantic Scholar/Crossref.

## 4. Tabel, Gambar, & Susunan BAB 3

- Tabel memakai `tblr` (1 halaman) atau `longtblr` (multi-halaman dengan caption otomatis berulang via `capcont` di `formatting.tex`).
- Gambar memakai `\begin{figure}[H]` mengarah ke `assets/diagrams/*.png`, wajib dirujuk di teks dengan `\ref{fig:...}`.
- **Susunan wajib BAB 3** (`bab3.tex`):
  1. `3.1 Rancangan Penelitian` (Scrum 4 sprint & tahapan)
  2. `3.2 Deskripsi Solusi dan Arsitektur Sistem` (10 modul: 4 Core + 6 Opsional termasuk `O6 · AI / MCP Assistant`)
  3. `3.3 Alur Proses Bisnis` (9 BPMN)
  4. `3.4 Pemodelan Fungsional dan Aliran Data` (Use Case & DFD Level 0–1 dalam 3 bagian agar terbaca)
  5. `3.5 Rancangan Basis Data` (ERD 21 tabel domain tanpa FK fisik lintas modul)
  6. `3.6 Rancangan Evaluasi Sistem` (*Flowchart* Evaluasi + 5 aspek evaluasi & parameter terukur **tanpa kuesioner UAT/SUS**)
  7. `3.7 Timeline Pengerjaan`

## 5. Larangan

- Jangan overclaim: klaim fitur harus merujuk kode atau desain resmi di `PA/docs/System design/`.
- Jangan tulis hasil uji di BAB 3 (itu ranah BAB 4); BAB 3 hanya berisi rancangan, parameter, dan skenario uji.
- Jangan edit `PA/latex/chapters/bab*.tex` tanpa melalui **Protokol Revisi Naskah** di `AGENTS.md` §2.0.
- Tiap paragraf teori di BAB 2 minimal menyertakan 1 sitasi.

## 6. Checklist Build (`PA/latex/`)

- [ ] `make proposal-v2` / `make buku` menghasilkan **0 Error**, **0 Warning**, **0 Undefined** di `build/*.log`
- [ ] Sitasi urut mulai `[1]` dari BAB 1, seluruh `\ref` cocok dengan `\label`/`label`
- [ ] Seluruh gambar PNG ada di `assets/diagrams/` dan ter-render dari `PA/docs/System design/`
- [ ] `make review-pdf` untuk versi review ber-highlight penguji, `make docx` bila butuh review Word (`pdf2docx`)
- [ ] Cover, nama/NIP pembimbing, dan penguji terverifikasi di `PA/latex/config/variables.tex`
