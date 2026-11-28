# Alur 10 — Pemesanan DP (Two-Phase Invoicing) & Refund Pembatalan Sewa

> **Status:** Resmi Disepakati (ADR-013)  
> **Tipe Notasi:** BPMN 2.0 Collaboration Diagram (Pool & Lane)  
> **Modul Terlibat:** `Lease`, `Finance`, `Building`, `Notification`  
> **Fokus Utama:** Panduan Alur Kerja Engineering & Referensi Pengujian Sistem  

---

## 1. Ringkasan Proses Bisnis

Diagram ini memodelkan dua siklus penting pada sistem manajemen kost general multi-gedung:
1. **Fase 1: Pemesanan Kamar & Uang Muka (Two-Phase Invoicing):**
   - Calon penghuni memilih kamar dan mengajukan reservasi.
   - Sistem mengunci ketersediaan unit kamar (`SELECT FOR UPDATE`).
   - Sistem memeriksa kebijakan pemesanan properti (`booking_fee_mode` di `building_settings`):
     - Jika gedung mengaktifkan uang tanda jadi (`FIXED_DP`), diterbitkan **Invoice #1: DP Tanda Jadi** dengan batas bayar 24 jam.
     - Calon penghuni membayar via Midtrans SNAP $\rightarrow$ Webhook callback memverifikasi tanda tangan kriptografis SHA-512.
     - Status sewa berubah menjadi `reserved` (kamar terkunci aman dan tidak bisa dipesan orang lain).
     - Menjelang tanggal mulai sewa (H-3), cron job scheduler otomatis menerbitkan **Invoice #2: Pelunasan** ($\text{Harga Sewa} - \text{DP}$).
     - Calon penghuni melunasi tagihan pelunasan $\rightarrow$ saat *check-in*, status sewa menjadi `active`.
2. **Fase 2: Pembatalan Sewa & Pengembalian Dana (Refund Semi-Manual — ADR-016):**
   - Sebelum status sewa menjadi `active` (*check-in*), penghuni (mandiri lewat portal) maupun pengelola (mewakili penghuni, mis. permintaan via WhatsApp) dapat mengajukan pembatalan beserta alasan dan rincian rekening bank tujuan (disimpan ke tabel `refund_requests` di modul `finance`). Setelah status `active`, pembatalan keluar lebih awal dicatat sebagai *early checkout* (`completed`) tanpa refund.
   - Sistem memeriksa jendela batas waktu pembatalan gedung (`cancellation_grace_days`, misal $\ge 14$ hari) serta konfigurasi potongan pembatalan (`cancellation_fee_type`: `NONE`/`PERCENTAGE`/`FIXED`, `cancellation_fee_value`):
     - **Jika melewati batas (`< cancellation_grace_days`):** Mengikuti `late_cancellation_policy` gedung: jika `FORFEIT`, uang DP/sewa hangus otomatis dan kamar dilepas ke `available`; jika `MANUAL_OVERRIDE`, pengelola tetap dapat menetapkan nominal refund sebagian secara manual.
     - **Jika memenuhi syarat:** Tiket pembatalan berstatus `requested` masuk ke menu **Refund Requests** dan pengelola menerima notifikasi penugasan.
   - Pengelola meninjau rincian rekening tujuan, mengonfirmasi atau menyesuaikan potongan pembatalan, lalu menyetujui (`approved`) atau menolak (`rejected`).
   - Pengelola mengeksekusi transfer bank secara mandiri (m-banking).
   - Pengelola mengunggah foto struk/bukti transfer resmi (`proof_url`) dan menekan tombol **"Selesaikan Refund"**.
   - Sistem otomatis mengubah status tiket menjadi `completed`, invoice menjadi `refunded`, status sewa menjadi `cancelled`, melepaskan unit kamar kembali ke publik menjadi `available`, dan mengirim kuitansi pembatalan berlampiran struk transfer ke nomor WhatsApp penghuni.

---

## 2. Berkas Diagram

1. **[`alur_pembatalan_dan_refund.html`](alur_pembatalan_dan_refund.html):** Diagram interaktif mandiri berbasis SVG murni dengan tombol unduh.
2. **[`alur_pembatalan_dan_refund.svg`](alur_pembatalan_dan_refund.svg):** Berkas vektor resolusi tanpa batas.
3. **[`alur_pembatalan_dan_refund.png`](alur_pembatalan_dan_refund.png):** Berkas raster resolusi tinggi (1340x730 px).

---

## 3. Kamus Data & Transisi Status (State Machine)

| Aktor | Aksi / Tugas | Kondisi Input | Status Output |
|---|---|---|---|
| **Penghuni** | Pengajuan Sewa | Kamar `available` | Sewa `pending_payment` |
| **Sistem** | Terbitkan Invoice DP | Mode `FIXED_DP` | Invoice DP `unpaid` |
| **Payment GW** | Settlement Webhook | Pembayaran sukses | Invoice DP `paid`, Sewa `reserved` |
| **Sistem (Cron)** | Trigger Pelunasan H-3 | $T_{\text{checkin}} - \text{today} \le 3$ hari | Invoice Pelunasan `unpaid` |
| **Penghuni** | Bayar Pelunasan | Invoice Pelunasan `unpaid` | Invoice Pelunasan `paid`, Sewa `active` |
| **Penghuni / Pengelola** | Ajukan Pembatalan | Sewa `reserved` (sebelum `active`) | Tiket Refund `requested` |
| **Pengelola** | Review & Setujui | Tiket Refund `requested` | Tiket Refund `approved` (atau `rejected`) |
| **Pengelola** | Transfer & Upload Struk | Tiket Refund `approved` | Tiket Refund `completed`, Invoice `refunded`, Sewa `cancelled`, Kamar `available` |
