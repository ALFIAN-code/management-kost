# Integrasi Antar Modul — NestJS Modular Monolith

**Terakhir diupdate:** 2026-11-28

## Prinsip Isolasi Modul (ADR-008, ADR-011, ADR-015)

1. Setiap modul bisnis (`auth`, `building`, `room`, `lease`, `finance`, `maintenance`, `inventory`, `guest`, `notification`, `ai-assistant`) didefinisikan sebagai `@Module()` NestJS terenkapsulasi.
2. **Dilarang mengimpor entity atau repository milik modul lain.** Setiap modul hanya mendaftarkan entity miliknya sendiri melalui `MikroOrmModule.forFeature([...])`.
3. **Modul Core (`M1`–`M4`) tidak boleh bergantung pada modul Opsional (`O1`–`O6`).**

## Empat Komponen Module Gateway (`Project/backend/src/gateway/`)

Seluruh komunikasi lintas modul wajib melewati `Module Gateway`:

| Komponen | Fungsi | Mekanisme |
|---|---|---|
| **QueryGateway** | Pembacaan data lintas modul (*read-only*) dan agregasi untuk Dashboard serta modul `ai-assistant` | Token/port interface terdeklarasi yang diekspos secara eksplisit oleh modul pemilik data |
| **EventBus** | Pemicu aksi mutasi asinkron antar-modul tanpa coupling langsung | `@nestjs/event-emitter` (*pub/sub* internal) |
| **ModuleRegistry** | Memeriksa status aktif modul opsional per gedung dari `building_settings` | Guard/helper pada endpoint & listener modul opsional |
| **TenantScopeGuard** | Menegakkan isolasi *row-level* `building_id` dari header `X-Building-ID` dan `user_roles` | NestJS Guard global/per-controller setelah `JwtAuthGuard` |

## Daftar Event Domain Utama

| Event | Penerbit | Pendengar (Jika Aktif di Gedung) | Aksi Lanjutan |
|---|---|---|---|
| `occupancy.created` | `lease` | `finance`, `notification` | `finance` terbitkan invoice awal (`DP`/`FULL_MONTH`), `notification` kirim info pemesanan |
| `occupancy.approved` | `lease` | `finance`, `notification` | Jika `pending_payment`, `finance` terbitkan invoice awal |
| `occupancy.cancelled` | `lease` / `finance` | `room`, `notification` | Lepaskan kamar ke `available`, kirim notifikasi pembatalan |
| `invoice.issued` | `finance` | `notification` | Kirim pengingat tagihan terbit (H-7 / H-3) |
| `invoice.paid` | `finance` | `lease`, `notification` | Ubah status sewa (`pending_payment` → `reserved` atau siap `active`), kirim kuitansi lunas |
| `refund.completed` | `finance` | `lease`, `notification` | Set `occupancies.status = cancelled`, kirim bukti transfer refund ke penghuni |
| `damage_report.created` | `maintenance` | `room`, `notification` | Tandai `rooms.physical_status = under_maintenance` jika fatal, kabari pengelola |
| `damage_report.resolved` | `maintenance` | `room`, `notification` | Pulihkan status fisik kamar bila perlu, kabari penghuni |
| `guest.overnight_charged` | `guest` | `finance` | Catat tagihan/denda biaya tamu menginap bila `finance` aktif |

## Pola Ports and Adapters untuk Layanan Eksternal (ADR-010)

Modul bisnis tidak boleh memanggil SDK atau HTTP API pihak ketiga secara langsung:
- **Payment:** Modul `finance` bergantung pada abstraksi `PaymentGatewayPort`; implementasi teknis Midtrans SNAP dan verifikasi signature webhook SHA-512 ditempatkan di `Project/backend/src/adapters/payment/MidtransAdapter`.
- **Notifikasi:** Modul `notification` bergantung pada `NotificationChannelPort`; implementasi pengiriman WhatsApp dan Email ditempatkan di `Project/backend/src/adapters/notification/WhatsAppAdapter` dan `EmailAdapter`.
