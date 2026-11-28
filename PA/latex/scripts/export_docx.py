#!/usr/bin/env python3
r"""
Konverter PDF hasil compile LaTeX (PA/latex/build/*.pdf) ke Microsoft Word (.docx)
menggunakan pdf2docx agar layout, sampul, margin, font, tabel, dan gambar
mengikuti hasil PDF LaTeX secara akurat.
"""

import argparse
import os
from pdf2docx import Converter

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

MODE_TO_PDF = {
    "proposal": "build/main_proposal_v2.pdf",
    "progres": "build/main_progres_v2.pdf",
    "buku": "build/main_buku.pdf",
    "review": "build/_rev_main_proposal_v2.pdf",
}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--mode", choices=list(MODE_TO_PDF.keys()), default="proposal")
    ap.add_argument("--pdf", default=None, help="Path PDF sumber (opsional)")
    ap.add_argument("--output", required=True, help="Path file .docx tujuan")
    args = ap.parse_args()

    pdf_rel = args.pdf or MODE_TO_PDF[args.mode]
    pdf_path = pdf_rel if os.path.isabs(pdf_rel) else os.path.join(BASE, pdf_rel)
    out_path = args.output if os.path.isabs(args.output) else os.path.join(BASE, args.output)

    if not os.path.exists(pdf_path):
        raise FileNotFoundError(f"PDF sumber tidak ditemukan: {pdf_path}")

    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    cv = Converter(pdf_path)
    try:
        cv.convert(out_path, start=0, end=None)
    finally:
        cv.close()

    print(f"DOCX generated from {os.path.relpath(pdf_path, BASE)}: {os.path.relpath(out_path, BASE)}")


if __name__ == "__main__":
    main()
