# API Style Guide — Federated

> Kontrak resmi REST API untuk backend NestJS dan frontend Flutter Web. Wajib diikuti di seluruh endpoint dan datasource.

**Terakhir diupdate:** 2026-11-28
**Tipe stack:** `fullstack` — NestJS (TypeScript) + Flutter Web

## Base URL & Dokumentasi

| Env | Base URL | Dokumentasi Swagger |
|---|---|---|
| Dev | `http://localhost:3000/api/v1` | `http://localhost:3000/api/docs` |
| Prod | `https://<domain>/api/v1` | `/api/docs` |

Prefix versi (`/api/v1`) konsisten untuk seluruh endpoint REST. Perubahan kontrak yang bersifat *breaking* wajib dicatat melalui ADR di `Docs/03_logs/DECISIONS.md`.

## Format Response Wrapper (Wajib)

Seluruh respons HTTP dari backend dibungkus melalui global `ResponseEnvelopeInterceptor` dan `GlobalExceptionFilter`:

### Respons Sukses
```json
{
  "status": true,
  "message": "OK",
  "data": {},
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 100,
    "totalPages": 5
  }
}
```
- Untuk single resource atau aksi non-paginasi, properti `meta` boleh dihilangkan (`undefined`) atau `null`.
- Dilarang mengembalikan array mentah di root JSON — selalu bungkus di dalam `data`.
- Flutter `RemoteDataSource` wajib mem-parsing amplop seragam (`status`, `message`, `data`, `meta`, `errors`).

### Respons Gagal / Error
```json
{
  "status": false,
  "message": "Validasi gagal",
  "data": null,
  "errors": {
    "durationMonths": ["Durasi sewa minimal untuk gedung ini adalah 3 bulan"]
  }
}
```

| Status HTTP | Arti | Penanganan Frontend |
|---|---|---|
| `200` / `201` | Sukses / Resource berhasil dibuat | Render `data` |
| `400` | Bad request / payload malformasi | Tampilkan pesan error |
| `401` | Token JWT hilang, tidak valid, atau kedaluwarsa | Redirect ke alur login Keycloak / refresh token |
| `403` | Forbidden (kurang permission RBAC atau akses lintas `building_id` / modul nonaktif) | Tampilkan pesan akses ditolak |
| `404` | Resource tidak ditemukan (atau berada di gedung lain) | Tampilkan state kosong / not found |
| `409` | Conflict (mis. kamar sudah terpesan pada rentang tanggal tersebut) | Tampilkan konflik jadwal |
| `422` | Unprocessable Entity (validasi DTO `class-validator` atau aturan bisnis) | Tampilkan field errors dari `errors` |
| `500` | Internal server error | Pesan generik ke user + log server |

## Autentikasi & Konteks Multi-Tenant

- **Auth Header:** `Authorization: Bearer <keycloak_access_token>`
  - Token diterbitkan oleh Keycloak OIDC dan diverifikasi secara *stateless* oleh `JwtAuthGuard` menggunakan JWKS.
  - Klaim `sub` dipetakan ke `users.keycloak_sub` (auto-provision pada login pertama).
- **Tenant Header:** `X-Building-ID: <building_uuid>`
  - Wajib pada endpoint domain yang terikat gedung.
  - Divalidasi oleh `TenantScopeGuard` terhadap tabel `user_roles`:
    - **Owner** (`building_id IS NULL` pada `user_roles`) boleh mengakses seluruh gedung.
    - **Pengelola & Penghuni** hanya boleh mengakses `building_id` yang ditugaskan kepada mereka; permintaan ke gedung lain ditolak dengan `HTTP 403`.
- **Module Toggle Guard:** Endpoint milik modul opsional (`O1`–`O6`) memeriksa `ModuleRegistry` terhadap `building_settings`; jika modul nonaktif pada gedung tersebut, server menolak permintaan dengan `HTTP 403` (`Modul tidak aktif untuk gedung ini`).

## Paginasi, Filter, Search, & Tanggal

- **Paginasi:** `?page=1&limit=20&sort=created_at:desc` (default `page=1`, `limit=20`, maks `limit=100`).
- **Filter & Search:** `?status=reserved&room_type_id=<uuid>&q=kata_kunci`
- **Format Tanggal & Waktu:**
  - Tanggal kalender (`start_date`, `end_date`, `due_date`): `YYYY-MM-DD` (ISO-8601).
  - Timestamp (`created_at`, `transaction_time`, dll.): ISO-8601 UTC (`YYYY-MM-DDTHH:mm:ss.sssZ`), disimpan sebagai `TIMESTAMPTZ`.

## Konvensi Penamaan Endpoint

Gunakan *plural kebab-case* dan pengelompokan sesuai 10 modul backend:
- **Auth (`M1`):** `GET /api/v1/auth/me`, `PUT /api/v1/auth/profile`, `GET/POST /api/v1/roles`, `GET /api/v1/permissions`, `POST /api/v1/staff`
- **Building (`M2`):** `GET/POST /api/v1/buildings`, `GET/PATCH /api/v1/buildings/:id/settings`
- **Room (`M3`):** `GET/POST /api/v1/room-types`, `GET/POST /api/v1/rooms`, `POST /api/v1/rooms/:id/images`
- **Lease (`M4`):** `GET/POST /api/v1/occupancies`, `POST /api/v1/occupancies/:id/approve`, `POST /api/v1/occupancies/:id/check-in`, `POST /api/v1/occupancies/:id/check-out`, `GET /api/v1/occupancy-dashboard`
- **Finance (`O1`):** `GET /api/v1/invoices`, `POST /api/v1/invoices/:id/pay-midtrans`, `POST /api/v1/invoices/:id/pay-manual`, `POST /api/v1/webhooks/midtrans`, `GET/POST /api/v1/refund-requests`, `POST /api/v1/refund-requests/:id/complete`, `GET/POST /api/v1/fines`, `GET/POST /api/v1/expenses`
- **Maintenance (`O2`):** `GET/POST /api/v1/damage-reports`, `PATCH /api/v1/damage-reports/:id/status`, `GET/POST /api/v1/maintenance-schedules`
- **Inventory (`O3`):** `GET/POST /api/v1/inventories`, `GET/POST /api/v1/room-inventories`
- **Guest (`O4`):** `GET/POST /api/v1/guests`, `POST /api/v1/guests/:id/check-out`
- **Notification (`O5`):** `GET /api/v1/notification-logs`, `POST /api/v1/invoices/:id/remind`
- **AI / MCP (`O6`):** Endpoint transport MCP JSON-RPC 2.0 (read-only) + proxy chat assistant bila diekspos ke dasbor web.
