# Getting Started — Federated

> Panduan setup environment lokal untuk manusia & AI. Selalu merujuk ke stack aktif (`NestJS + PostgreSQL + Keycloak + Flutter Web`).

**Terakhir diupdate:** 2026-11-28

## Prasyarat

| Kebutuhan | Versi minimal | Cara cek |
|---|---|---|
| Node.js | 20+ (disarankan 22/26) | `node -v` |
| npm | 10+ | `npm -v` |
| Flutter SDK | 3.41.x (channel stable) | `flutter --version` |
| Docker & Docker Compose | 24+ / Compose v2 | `docker --version && docker compose version` |

## Struktur Workspace Aktif

- `Project/infra/` — Orkestrasi container (`docker-compose.yml`), konfigurasi realm Keycloak, dan `.env.example`. *(Di-scaffold pada Sprint 0 Bagian C)*
- `Project/backend/` — Backend NestJS + MikroORM + PostgreSQL. *(Di-scaffold pada Sprint 0 Bagian C)*
- `Project/frontend/` — Frontend Flutter Web Clean Architecture. *(Di-scaffold pada Sprint 0 Bagian C)*
- `_legacy/` — Arsip kode lama (Laravel + Flutter lama), *gitignored*, hanya sebagai referensi.

## Langkah Setup Lokal (Setelah Sprint 0 Bagian C)

```bash
# 1. Jalankan PostgreSQL & Keycloak
cd Project/infra
cp .env.example .env
docker compose up -d postgres keycloak

# 2. Setup & jalankan Backend (NestJS)
cd ../backend
cp .env.example .env
npm install
npx mikro-orm migration:up
npm run start:dev

# 3. Setup & jalankan Frontend (Flutter Web)
cd ../frontend
flutter pub get
flutter run -d chrome
```

## Verifikasi Setup Berhasil

- [ ] Container `postgres` dan `keycloak` berstatus `healthy` / berjalan normal.
- [ ] `GET http://localhost:3000/api/v1/health` mengembalikan status `200` dengan amplop JSON standar.
- [ ] Swagger UI terbuka di `http://localhost:3000/api/docs`.
- [ ] Login melalui Keycloak OIDC dari Flutter Web berhasil dan `GET /api/v1/auth/me` mengembalikan profil user.
- [ ] `flutter analyze` menghasilkan 0 issue dan test backend lulus.
