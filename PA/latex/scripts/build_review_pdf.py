#!/usr/bin/env python3
r"""
Generate PDF versi Review Dosen dengan highlight berwarna per Penguji
tanpa mengubah file sumber asli di chapters/bab1.tex .. bab3.tex.

Output: output/review/Review_Proposal_PA_V2_<Nama>_<NRP>_v1.x.pdf
"""

import glob
import os
import re
import subprocess
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

PREAMBLE_EXTRA = r"""
% ── Highlight Review Dosen (Sementara) ───────────────────────
\usepackage[most]{tcolorbox}
\definecolor{revP1Bg}{HTML}{FEF9C3}
\definecolor{revP1Border}{HTML}{CA8A04}
\definecolor{revP2Bg}{HTML}{DCFCE7}
\definecolor{revP2Border}{HTML}{16A34A}
\definecolor{revP3Bg}{HTML}{E0F2FE}
\definecolor{revP3Border}{HTML}{0284C7}

\newtcolorbox{revbox}[2]{%
  enhanced, breakable,
  colback=#1Bg, colframe=#1Border,
  boxrule=0pt, leftrule=3.5pt,
  arc=2pt, left=6pt, right=6pt, top=5pt, bottom=5pt,
  before skip=6pt, after skip=6pt,
  title={\scriptsize\bfseries\textcolor{#1Border}{#2}},
  attach title to upper={\par\smallskip}
}

\newcommand{\revbanner}[2]{%
  \noindent\colorbox{#1Bg}{\parbox{\dimexpr\linewidth-2\fboxsep\relax}{%
    \scriptsize\bfseries\textcolor{#1Border}{$\blacktriangleright$ #2}%
  }}\par\nopagebreak\vspace{2pt}%
}
"""

LEGEND_BOX = r"""
\begin{tcolorbox}[
  colback=gray!8, colframe=gray!60, boxrule=0.8pt, arc=3pt,
  left=8pt, right=8pt, top=6pt, bottom=6pt,
  title={\small\bfseries PANDUAN HIGHLIGHT REVISI UNTUK REVIEW DOSEN (VERSI SEMENTARA)}
]
\small
Dokumen ini menandai bagian-bagian yang telah direvisi sesuai catatan masing-masing penguji:
\begin{enumerate}[label=\arabic*., leftmargin=*, itemsep=2pt]
  \item \colorbox{revP1Bg}{\textbf{\textcolor{revP1Border}{Kuning --- Revisi Penguji 1:}}} Perbandingan jumlah modul sistem lama vs sistem baru (\texttt{1.1}, \texttt{2.1.2}, \texttt{Tabel 2.2}), ERD sistem lama 34 tabel (\texttt{Gambar 2.2}), serta detail parameter, instrumen, dan skenario evaluasi (\texttt{3.6.2}, \texttt{Tabel 3.5}, \texttt{Tabel 3.6}).
  \item \colorbox{revP2Bg}{\textbf{\textcolor{revP2Border}{Hijau --- Revisi Penguji 2:}}} Perbaikan alur latar belakang (\texttt{1.1}), penyederhanaan \& sinkronisasi 5 poin Permasalahan--Tujuan (\texttt{1.2}, \texttt{1.4}), konversi \textit{bullets} ke \textit{numbering} (\texttt{1.5}, \texttt{2.2.12}, \texttt{2.3}, \texttt{Bab 3}), penataan ulang susunan Bab~3 (\texttt{3.1 Rancangan Penelitian} s.d. \texttt{3.7 Timeline}), dan \textit{Flowchart} Evaluasi (\texttt{Gambar 3.18}).
  \item \colorbox{revP3Bg}{\textbf{\textcolor{revP3Border}{Biru --- Revisi Penguji 3:}}} Penambahan dan peresmian 1 modul mandiri \texttt{AI / MCP Assistant} (modul ke-10) dalam arsitektur \textit{Modular Monolith} (\texttt{Bab 1}, \texttt{Tabel 2.2}, \texttt{3.2}, \texttt{Tabel 3.1--3.2}, \texttt{3.5}, \texttt{3.6.2}).
\end{enumerate}
\end{tcolorbox}
"""


def read_text(rel_path):
    with open(os.path.join(BASE, rel_path), encoding="utf-8") as f:
        return f.read()


def wrap_block(txt, start_marker, end_marker, color, label):
    s = txt.find(start_marker)
    if s == -1:
        print(f"WARNING: start marker not found for {label}: {start_marker[:50]!r}")
        return txt
    e = txt.find(end_marker, s)
    if e == -1:
        print(f"WARNING: end marker not found for {label}: {end_marker[:50]!r}")
        return txt
    e_end = e + len(end_marker)
    inner = txt[s:e_end]
    wrapped = f"\\begin{{revbox}}{{{color}}}{{{label}}}\n{inner}\n\\end{{revbox}}"
    return txt[:s] + wrapped + txt[e_end:]


def insert_banner_before(txt, marker, color, label):
    idx = txt.find(marker)
    if idx == -1:
        print(f"WARNING: banner marker not found for {label}: {marker[:50]!r}")
        return txt
    banner = f"\\revbanner{{{color}}}{{{label}}}\n"
    return txt[:idx] + banner + txt[idx:]


def transform_bab1(txt):
    # Tambah kotak legenda di bawah \chapter{PENDAHULUAN}
    txt = txt.replace(
        r"\chapter{PENDAHULUAN}",
        r"\chapter{PENDAHULUAN}" + "\n" + LEGEND_BOX,
        1,
    )
    # 1.1 Paragraf 3 & 4 (Perbaikan latar belakang + perbandingan modul + Modul AI)
    txt = wrap_block(
        txt,
        r"Upaya digitalisasi sebelumnya telah dirintis",
        r"mempercepat pengambilan keputusan operasional.",
        "revP1",
        r"Revisi Penguji 1, 2 \& 3 --- Perbandingan 4 Proyek Lama (34 Tabel) vs 10 Modul Baru + Modul AI",
    )
    # 1.2 Permasalahan (5 poin)
    txt = wrap_block(
        txt,
        r"Berdasarkan latar belakang tersebut, permasalahan yang diangkat",
        "keamanan Modul AI?\n" + r"\end{enumerate}",
        "revP2",
        r"Revisi Penguji 2 \& 3 --- Penyederhanaan 5 Rumusan Masalah (Sinkron 1-ke-1 dengan Tujuan \& Modul AI)",
    )
    # 1.4 Tujuan (5 poin)
    txt = wrap_block(
        txt,
        r"Selaras dengan permasalahan yang dirumuskan, tujuan",
        "Modul AI.\n" + r"\end{enumerate}",
        "revP2",
        "Revisi Penguji 2 --- Penyederhanaan 5 Tujuan Penelitian (Sinkron 1-ke-1 dengan Permasalahan)",
    )
    # 1.5 Manfaat (numbering)
    txt = wrap_block(
        txt,
        r"\subsubsection{Bagi Pemilik dan Pengelola Properti}",
        "berlampiran foto.\n" + r"\end{enumerate}",
        "revP2",
        "Revisi Penguji 2 --- Konversi Bullets ke Numbering",
    )
    return txt


def transform_bab2(txt):
    # 2.1.1 poin 2 (34 Tabel Domain)
    txt = wrap_block(
        txt,
        r"\item \textbf{Model Bisnis Bercabang dan Pembengkakan Basis Data (34 Tabel Domain):}",
        r"menjadi rumit~\cite{rizal2025,bagus2025}.",
        "revP1",
        "Revisi Penguji 1 --- Penyelarasan 34 Tabel Domain Sistem Lama",
    )
    # 2.1.2 narasi perbandingan modul
    txt = wrap_block(
        txt,
        r"Sistem lama merupakan gabungan dari \textbf{4 proyek akhir terpisah}",
        r"di Bab~III.",
        "revP1",
        "Revisi Penguji 1 --- Perbandingan Jumlah Modul Sistem Lama vs 10 Modul Sistem Baru",
    )
    # Banner untuk Gambar 2.2 ERD Lama baru & Tabel 2.2 Perbandingan
    txt = insert_banner_before(
        txt,
        r"\begin{figure}[H]" + "\n  \\centering\n  \\includegraphics[width=0.98\\textwidth,height=0.75\\textheight,keepaspectratio]{assets/diagrams/bab2_02_erd_lama.png}",
        "revP1",
        r"Revisi Penguji 1 --- Diagram ERD Sistem Lama Baru (34 Tabel Domain \& RBAC)",
    )
    txt = insert_banner_before(
        txt,
        r"\begin{table}[H]" + "\n  \\centering\n  \\caption{Perbandingan Sistem Lama",
        "revP1",
        r"Revisi Penguji 1 \& 3 --- Tabel 2.2 Perbandingan Sistem Lama vs Sistem Baru (10 Modul + AI)",
    )
    # 2.2.12 numbering
    txt = wrap_block(
        txt,
        r"\begin{enumerate}[label=\arabic*., leftmargin=*]" + "\n  \\item \\textbf{Contoh Respons Gagal",
        "di bawah batas minimum gedung.\n" + r"\end{enumerate}",
        "revP2",
        "Revisi Penguji 2 --- Konversi Bullets ke Numbering",
    )
    # 2.3 Penelitian Terkait numbering
    txt = wrap_block(
        txt,
        r"\begin{enumerate}[label=\arabic*., leftmargin=*]" + "\n  \\item \\textbf{Wahyuni (2025)",
        "memicu \\textit{tight coupling}.\n" + r"\end{enumerate}",
        "revP2",
        "Revisi Penguji 2 --- Format Daftar Bernomor Penelitian Terkait",
    )
    return txt


def transform_bab3(txt):
    # 3.1 Rancangan Penelitian
    txt = wrap_block(
        txt,
        r"Penelitian ini dilaksanakan menggunakan pendekatan",
        r"pada Subbab~\ref{sec:rancangan_evaluasi}." + "\n" + r"\end{enumerate}",
        "revP2",
        "Revisi Penguji 2 --- Penambahan Subbab 3.1 Rancangan Penelitian (Scrum 4 Sprint)",
    )
    # 3.2.1 poin 2 & 6 (10 modul + AI)
    txt = wrap_block(
        txt,
        r"\item \textbf{Backend dibagi menjadi sepuluh modul yang terpisah tegas.}",
        r"milik penanya.",
        "revP3",
        r"Revisi Penguji 3 --- Penegasan 10 Modul \& Modul Mandiri AI / MCP Assistant",
    )
    # Banner Tabel 3.1 & Tabel 3.2
    txt = insert_banner_before(
        txt,
        r"\begin{longtblr}[" + "\n  caption = {Daftar Fitur Sistem}",
        "revP3",
        "Revisi Penguji 3 --- F17 Asisten Analitik AI sebagai Modul Opsional AI / MCP Assistant",
    )
    txt = insert_banner_before(
        txt,
        r"\begin{longtblr}[" + "\n  caption = {Klasifikasi Modul Core dan Opsional}",
        "revP3",
        "Revisi Penguji 3 --- Klasifikasi 10 Modul (4 Core + 6 Opsional Termasuk AI / MCP Assistant)",
    )
    # 3.2.4 Arsitektur Backend (perbaikan penjelasan)
    txt = wrap_block(
        txt,
        r"Berdasarkan Gambar~\ref{fig:arsitektur_backend}, arsitektur \textit{backend} NestJS",
        "kode modul bisnis.\n    \\end{enumerate}\n\\end{enumerate}",
        "revP3",
        r"Revisi Penguji 3 \& Perbaikan Penjelasan --- Tier Inti, Tier Opsional, Module Gateway, \& Interface/Outbound Adapters",
    )
    # 3.5.1 poin 10 (O6 AI / MCP Assistant)
    txt = wrap_block(
        txt,
        r"\item \textbf{O6 --- AI / MCP Assistant (Opsional):}",
        r"penyaringan klaim \texttt{building\_id}." + "\n    " + r"\end{enumerate}",
        "revP3",
        "Revisi Penguji 3 --- Posisi Modul AI / MCP Assistant pada Rancangan Basis Data",
    )
    # 3.6.1 Flowchart Evaluasi
    txt = insert_banner_before(
        txt,
        r"\begin{figure}[H]" + "\n  \\centering\n  \\includegraphics[width=0.92\\textwidth,height=0.78\\textheight,keepaspectratio]{assets/diagrams/bab3_18_flowchart_evaluasi.png}",
        "revP2",
        "Revisi Penguji 2 --- Penambahan Flowchart Evaluasi Sistem",
    )
    # 3.6.2 Parameter & Skenario Evaluasi
    txt = insert_banner_before(
        txt,
        r"\begin{longtblr}[" + "\n  caption = {Rancangan Parameter dan Metode Evaluasi Sistem}",
        "revP1",
        r"Revisi Penguji 1, 2 \& 3 --- Detail Parameter, Metode Evaluasi 5 Aspek (Termasuk Modul AI)",
    )
    txt = insert_banner_before(
        txt,
        r"\begin{table}[H]" + "\n  \\centering\n  \\caption{Rancangan Skenario Pengujian Kombinasi Modul Lego}",
        "revP1",
        r"Revisi Penguji 1 \& 3 --- Skenario Kombinasi 10 Modul (A--E) Termasuk Uji Modul AI",
    )
    # 3.7 Timeline Pengerjaan
    txt = insert_banner_before(
        txt,
        r"\begin{table}[H]" + "\n  \\centering\n  \\caption{Timeline Pengerjaan Proyek Akhir}",
        "revP2",
        "Revisi Penguji 2 --- Penambahan Timeline Pengerjaan Proyek Akhir",
    )
    return txt


def get_next_version_path():
    vars_txt = read_text("config/variables.tex")
    nama_m = re.search(r"\\newcommand\{\\NamaMahasiswa\}\{([^}]*)\}", vars_txt)
    nrp_m = re.search(r"\\newcommand\{\\NRP\}\{([^}]*)\}", vars_txt)
    nama = nama_m.group(1).strip().replace(" ", "_") if nama_m else "Mahasiswa"
    nrp = nrp_m.group(1).strip() if nrp_m else "NRP"
    out_dir = os.path.join(BASE, "output", "review")
    os.makedirs(out_dir, exist_ok=True)
    existing = glob.glob(os.path.join(out_dir, f"Review_Proposal_PA_V2_{nama}_{nrp}_v1.*.pdf"))
    nums = [int(m.group(1)) for f in existing if (m := re.search(r"_v1\.(\d+)\.pdf$", f))]
    ver = f"v1.{max(nums) + 1 if nums else 0}"
    return os.path.join(out_dir, f"Review_Proposal_PA_V2_{nama}_{nrp}_{ver}.pdf")


def main():
    tmp_files = []
    try:
        # 1. Tulis file sementara _rev_bab1..3.tex
        for idx, fn in [(1, transform_bab1), (2, transform_bab2), (3, transform_bab3)]:
            src = read_text(f"chapters/bab{idx}.tex")
            out_tex = fn(src)
            p = os.path.join(BASE, "chapters", f"_rev_bab{idx}.tex")
            with open(p, "w", encoding="utf-8") as f:
                f.write(out_tex)
            tmp_files.append(p)

        # 2. Tulis _rev_packages.tex
        pkg_src = read_text("config/packages.tex") + "\n" + PREAMBLE_EXTRA
        pkg_p = os.path.join(BASE, "config", "_rev_packages.tex")
        with open(pkg_p, "w", encoding="utf-8") as f:
            f.write(pkg_src)
        tmp_files.append(pkg_p)

        # 3. Tulis _rev_main_proposal.tex & _rev_main_proposal_v2.tex
        mp_src = read_text("main_proposal.tex")
        mp_src = mp_src.replace(r"\input{config/packages}", r"\input{config/_rev_packages}")
        mp_src = mp_src.replace(r"\input{chapters/bab1}", r"\input{chapters/_rev_bab1}")
        mp_src = mp_src.replace(r"\input{chapters/bab2}", r"\input{chapters/_rev_bab2}")
        mp_src = mp_src.replace(r"\input{chapters/bab3}", r"\input{chapters/_rev_bab3}")
        mp_p = os.path.join(BASE, "_rev_main_proposal.tex")
        with open(mp_p, "w", encoding="utf-8") as f:
            f.write(mp_src)
        tmp_files.append(mp_p)

        mp2_src = "\\def\\VersiDua{}\n\\input{_rev_main_proposal}\n"
        mp2_p = os.path.join(BASE, "_rev_main_proposal_v2.tex")
        with open(mp2_p, "w", encoding="utf-8") as f:
            f.write(mp2_src)
        tmp_files.append(mp2_p)

        # 4. Compile dengan latexmk
        env = os.environ.copy()
        env["PATH"] = "/Library/TeX/texbin:" + env.get("PATH", "")
        subprocess.run(["latexmk", "-pdf", "_rev_main_proposal_v2.tex"], cwd=BASE, env=env, check=True)

        # 5. Salin output PDF ke output/review/...
        build_pdf = os.path.join(BASE, "build", "_rev_main_proposal_v2.pdf")
        out_pdf = get_next_version_path()
        import shutil
        shutil.copy2(build_pdf, out_pdf)
        print(f"==> Review PDF generated: {os.path.relpath(out_pdf, BASE)}")
    finally:
        for p in tmp_files:
            if os.path.exists(p):
                os.remove(p)
        for ext in [".fdb_latexmk", ".fls"]:
            fp = os.path.join(BASE, "_rev_main_proposal_v2" + ext)
            if os.path.exists(fp):
                os.remove(fp)


if __name__ == "__main__":
    main()
