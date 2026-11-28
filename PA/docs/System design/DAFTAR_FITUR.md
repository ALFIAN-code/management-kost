# Daftar Kebutuhan & Fitur Sistem (System Features Specification)

> Status: **Resmi Disepakati (ADR-008 & ADR-009)**  
> Lokasi Terpusat: **`PA/docs/System design/DAFTAR_FITUR.md`**  
> Sumber Kebenaran Tunggal (*Single Source of Truth*) untuk Rekayasa Sistem.

---

## 1. Klasifikasi Arsitektur Fitur

Sistem dirancang *as dynamic as possible* untuk mendukung berbagai skenario properti hunian bersama (rumah kost komersial, asrama gratis, mes karyawan, pondok pesantren) dalam **10 modul terenkapsulasi (4 Modul Core + 6 Modul Opsional)**:
1. **Modul Core (`M1–M4` + tampilan `Occupancy Dashboard`):** Fondasi wajib aktif di semua properti.
2. **Modul Opsional (`O1–O6` — Plug & Play per Gedung):** Enam modul penunjang yang dapat diaktifkan atau dinonaktifkan per gedung, meliputi `Finance & Billing` (`O1`), `Maintenance & Facility` (`O2`), `Asset & Inventory` (`O3`), `Guest Logging` (`O4`), `Notification Service` (`O5`), dan **`AI / MCP Assistant` (`O6`)**.

---

## 2. Rincian Fitur Core (Wajib Selalu Aktif)

| Kode | Nama Fitur | Modul Domain | Aturan Bisnis & Fungsionalitas |
|---|---|---|---|
| **F01** | **Autentikasi Pengguna & Profil** | User & Access Control | Registrasi akun, autentikasi sesi token, pengelolaan profil identitas, kontak, dan biodata dasar penghuni/staf. |
| **F02** | **Dynamic RBAC & Role Builder** | User & Access Control | Menyediakan *permission sets* granular bawaan + fitur pembuatan peran kustom (*custom roles*) secara dinamis oleh pengguna dengan memilih centang izin. |
| **F03** | **Manajemen Multi-Gedung** | Property & Building | Master data gedung/properti multi-lokasi (nama, alamat, kontak penanggung jawab) dan konfigurasi modul aktif per gedung. |
| **F04** | **Kebijakan Konfigurasi Gedung** | Property & Building | Konfigurasi aturan huni dan sakelar 6 modul opsional per gedung (`is_finance_active`, `is_maintenance_active`, `is_inventory_active`, `is_guest_active`, `is_notification_active`, `is_ai_active`): durasi minimal sewa (`min_rental_months`), mode alokasi (`booking_policy`: Admin-Only, Self-Service Approval, Self-Service Instant), kebijakan pembayaran pemesanan (`booking_fee_mode`: `FULL_MONTH`, `FIXED_DP`, `NO_DP`), nominal DP (`dp_amount`), masa kedaluwarsa DP (`dp_expiry_hours`), tenggat pelunasan DP (`settlement_lead_days`), batas hari refund (`cancellation_grace_days`), jenis dan nilai potongan pembatalan (`cancellation_fee_type`: `NONE`/`PERCENTAGE`/`FIXED`, `cancellation_fee_value`), kebijakan pembatalan terlambat (`late_cancellation_policy`: `FORFEIT`/`MANUAL_OVERRIDE`), dan tenggat terbit tagihan berkala (`auto_invoice_lead_days`). |
| **F05** | **Master Kamar & Kapasitas Fisik** | Room Management | Data fisik kamar (nomor, lantai, tipe, harga dasar), **kapasitas maksimal unit (orang/ranjang)**, status fisik unit (`available` / `under_maintenance`). Terpisah dari data jadwal. |
| **F06** | **Alokasi & Penempatan Hunian** | Occupancy & Schedule | Alokasi dinamis orang $\leftrightarrow$ kamar $\leftrightarrow$ rentang waktu huni, validasi anti-bentrok kuota/jadwal, siklus status huni resmi (`pending_approval` $\rightarrow$ `pending_payment` $\rightarrow$ `reserved` $\rightarrow$ `active` $\rightarrow$ `completed`; cabang terminal: `rejected`, `expired`, `cancelled`). |
| **F07** | **Dashboard Monitoring Hunian** | Occupancy Dashboard | Visualisasi denah kamar, status ketersediaan unit *real-time*, dan pemantauan daftar penghuni aktif per gedung. |

---

## 3. Rincian Fitur Opsional (Plug & Play per Gedung)

| Kode | Nama Fitur | Modul Domain | Aturan Bisnis & Fungsionalitas | Skenario Penggunaan |
|---|---|---|---|---|
| **F08** | **Penagihan Sewa Berkala & DP** | Finance & Billing | Penerbitan invoice otomatis per siklus huni. Mengadopsi pola *Two-Phase Invoicing* untuk penanganan DP (Invoice DP terbit saat booking + Invoice Pelunasan H-3 sebelum masuk) tanpa tabel cicilan; siklus sewa bulan berikutnya memakai *Anniversary Billing Cycle* (jatuh tempo sesuai tanggal mulai huni). | **Aktif:** Kost / Komersial.<br>**Mati:** Asrama / Mes / Pondok gratis. |
| **F09** | **Pembayaran Digital, Kasir & Refund** | Finance & Billing | Pembayaran digital otomatis via Midtrans SNAP (VA/QRIS) dengan webhook settlement + pembayaran manual diverifikasi admin. Dilengkapi alur **Pengembalian Dana (*Refund*) Semi-Manual** (tabel `refund_requests`, ADR-016): dapat diajukan sebelum status `active` oleh penghuni maupun pengelola (mewakili penghuni), menghitung potongan pembatalan & kebijakan terlambat sesuai konfigurasi gedung (`FORFEIT`/`MANUAL_OVERRIDE`), verifikasi di menu *Refund Requests*, transfer m-banking + unggah struk bukti transfer (`proof_url`), serta pelepasan otomatis unit kamar menjadi *available* (pasca-check-in `active` dicatat sebagai *early checkout* tanpa refund). | Aktif jika properti memungut pembayaran sewa / memfasilitasi pembatalan berbayar. |
| **F10** | **Denda Keterlambatan Flat** | Finance & Billing | Penambahan denda flat otomatis jika invoice melewati batas tanggal jatuh tempo + masa tenggang (*grace period*). | Toggleable per gedung. |
| **F11** | **Pengeluaran Operasional (*Expenses*)** | Finance & Billing | Pencatatan kas keluar riil gedung (listrik PLN, air PAM, WiFi, gaji staf, perlengkapan, servis) + unggah foto nota/struk untuk laporan laba bersih. | Aktif untuk transparansi arus kas operasional. |
| **F12** | **Tiket Kerusakan Fasilitas** | Maintenance | Penghuni mengajukan komplain kerusakan + foto bukti; pengelola verifikasi & tugaskan teknisi; isolasi status kamar menjadi `under_maintenance` jika fatal. | Aktif jika properti butuh tiket aduan fasilitas digital. |
| **F13** | **Pemeliharaan Rutin Berkala** | Maintenance | Agenda perawatan preventif berkala fasilitas umum (servis AC, kuras toren, fogging) + sistem pengingat H-7 + catat realisasi biaya servis. | Aktif untuk pemeliharaan terjadwal fasilitas gedung. |
| **F14** | **Inventarisasi & Audit Aset** | Asset & Inventory | Pendataan perabotan/barang per kamar + inspeksi checklist kondisi fisik barang (baik/rusak/hilang) saat momen *check-in* dan *check-out*. | Aktif jika gedung memiliki fasilitas furnitur lengkap. |
| **F15** | **Pengawasan Buku Tamu** | Guest Logging | Pencatatan tamu berkunjung (check-in/check-out) + opsi penambahan biaya inap ke invoice penghuni jika tamu menginap melebihi batas waktu. | Aktif jika properti menerapkan aturan jam malam/tamu. |
| **F16** | **Notifikasi Otomatis & Pengingat Manual** | Notification | Otomasi pengiriman pesan via WhatsApp/Email saat invoice terbit (H-7), pengingat jatuh tempo (H-1), peringatan hari H, konfirmasi bayar lunas, dan aduan selesai. Dilengkapi tombol aksi **"Kirim Pengingat" (*Manual Reminder Trigger*)** pada antarmuka tagihan pengelola untuk menagih penghuni secara fleksibel sewaktu-waktu. | Aktif jika terhubung ke gateway pesan eksternal. |

---

## 4. Modul Opsional ke-6: Asisten Kecerdasan Buatan (`O6 · AI / MCP Assistant`)

| Kode | Nama Fitur | Modul Domain | Aturan Bisnis & Fungsionalitas | Posisi Arsitektur |
|---|---|---|---|---|
| **F17** | **Asisten Cerdas Analitik** | `AI / MCP Assistant` (`O6` — Opsional) | Layanan kueri analitik *read-only* bagi Asisten AI berbasis protokol Model Context Protocol (JSON-RPC 2.0) untuk menjawab pertanyaan okupansi, ketersediaan, keuangan, dan tiket komplain sesuai hak gedung (`building_id`). | Modul ke-10 mandiri (*stateless read-only*) yang membaca data melalui *Query Gateway* tanpa menambah tabel transaksi bisnis. |

---

## 5. Hubungan Fitur dengan Alur BPMN
Seluruh fitur di atas terhubung langsung dengan Alur Proses Bisnis di folder:
`PA/docs/System design/02-BPMN/`
* F03, F04, F05, F06, F07 $\rightarrow$ `01_alokasi_penempatan_hunian/`
* F08, F09, F10 $\rightarrow$ `02_penagihan_pembayaran/` (serta `10_pembatalan_sewa_dan_refund/` untuk pembatalan & refund semi-manual)
* F12 $\rightarrow$ `03_laporan_kerusakan_fasilitas/`
* F13 $\rightarrow$ `04_pemeliharaan_rutin_berkala/`
* F11 $\rightarrow$ `05_pengeluaran_operasional/`
* F15 $\rightarrow$ `06_pengawasan_buku_tamu/`
* F01, F02 $\rightarrow$ `07_pengaturan_hak_akses_dinamis/`
* F14 $\rightarrow$ `08_pendataan_inventaris_aset/`
* F17 $\rightarrow$ `09_konsultasi_ai_mcp/`
* F16 $\rightarrow$ Terpasang sebagai event listener di Alur 01, 02, 03, 04.
