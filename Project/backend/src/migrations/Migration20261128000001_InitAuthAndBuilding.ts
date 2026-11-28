import { Migration } from '@mikro-orm/migrations';

export class Migration20261128000001_InitAuthAndBuilding extends Migration {
  override async up(): Promise<void> {
    this.addSql('CREATE EXTENSION IF NOT EXISTS "pgcrypto";');

    // M1: User & Access Control (Core)
    this.addSql(`
      CREATE TABLE IF NOT EXISTS "users" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "keycloak_sub" varchar(255) NOT NULL UNIQUE,
        "name" varchar(255) NOT NULL,
        "email" varchar(255) NOT NULL UNIQUE,
        "phone" varchar(50),
        "is_active" boolean NOT NULL DEFAULT true,
        "last_login_at" timestamptz,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);

    this.addSql(`
      CREATE TABLE IF NOT EXISTS "user_profiles" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "user_id" uuid NOT NULL UNIQUE REFERENCES "users"("id") ON DELETE CASCADE,
        "nik_ktp" varchar(50),
        "gender" varchar(20),
        "address" text,
        "emergency_contact_name" varchar(255),
        "emergency_contact_phone" varchar(50),
        "photo_url" varchar(500),
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);

    this.addSql(`
      CREATE TABLE IF NOT EXISTS "roles" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "name" varchar(100) NOT NULL UNIQUE,
        "display_name" varchar(150) NOT NULL,
        "description" text,
        "is_system" boolean NOT NULL DEFAULT false,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);

    this.addSql(`
      CREATE TABLE IF NOT EXISTS "permissions" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "name" varchar(150) NOT NULL UNIQUE,
        "module" varchar(100) NOT NULL,
        "description" text,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);

    this.addSql(`
      CREATE TABLE IF NOT EXISTS "user_roles" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "user_id" uuid NOT NULL REFERENCES "users"("id") ON DELETE CASCADE,
        "role_id" uuid NOT NULL REFERENCES "roles"("id") ON DELETE CASCADE,
        "building_id" uuid,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);
    this.addSql(
      'CREATE INDEX IF NOT EXISTS "idx_user_roles_building_id" ON "user_roles" ("building_id");',
    );
    this.addSql(
      'CREATE UNIQUE INDEX IF NOT EXISTS "uq_user_roles_global" ON "user_roles" ("user_id", "role_id") WHERE "building_id" IS NULL;',
    );
    this.addSql(
      'CREATE UNIQUE INDEX IF NOT EXISTS "uq_user_roles_building" ON "user_roles" ("user_id", "role_id", "building_id") WHERE "building_id" IS NOT NULL;',
    );

    this.addSql(`
      CREATE TABLE IF NOT EXISTS "role_permissions" (
        "role_id" uuid NOT NULL REFERENCES "roles"("id") ON DELETE CASCADE,
        "permission_id" uuid NOT NULL REFERENCES "permissions"("id") ON DELETE CASCADE,
        PRIMARY KEY ("role_id", "permission_id")
      );
    `);

    // M2: Property & Building (Core) — nol FK lintas modul
    this.addSql(`
      CREATE TABLE IF NOT EXISTS "buildings" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "code" varchar(50) NOT NULL UNIQUE,
        "name" varchar(255) NOT NULL,
        "address" text NOT NULL,
        "total_rooms" integer NOT NULL DEFAULT 0,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);

    this.addSql(`
      CREATE TABLE IF NOT EXISTS "building_settings" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "building_id" uuid NOT NULL UNIQUE REFERENCES "buildings"("id") ON DELETE CASCADE,
        "booking_policy" varchar(50) NOT NULL DEFAULT 'SELF_SERVICE_APPROVAL',
        "min_rental_months" integer NOT NULL DEFAULT 1,
        "booking_fee_mode" varchar(50) NOT NULL DEFAULT 'FULL_MONTH',
        "dp_amount" numeric(14,2) NOT NULL DEFAULT 0.00,
        "dp_expiry_hours" integer NOT NULL DEFAULT 24,
        "settlement_lead_days" integer NOT NULL DEFAULT 3,
        "cancellation_grace_days" integer NOT NULL DEFAULT 14,
        "cancellation_fee_type" varchar(30) NOT NULL DEFAULT 'PERCENTAGE',
        "cancellation_fee_value" numeric(14,2) NOT NULL DEFAULT 0.00,
        "late_cancellation_policy" varchar(30) NOT NULL DEFAULT 'FORFEIT',
        "is_finance_active" boolean NOT NULL DEFAULT true,
        "is_maintenance_active" boolean NOT NULL DEFAULT true,
        "is_guest_active" boolean NOT NULL DEFAULT true,
        "is_inventory_active" boolean NOT NULL DEFAULT true,
        "is_notification_active" boolean NOT NULL DEFAULT true,
        "is_ai_active" boolean NOT NULL DEFAULT true,
        "curfew_time" time,
        "fine_daily_rate" numeric(14,2) NOT NULL DEFAULT 0.00,
        "auto_invoice_lead_days" integer NOT NULL DEFAULT 7,
        "created_at" timestamptz NOT NULL DEFAULT now(),
        "updated_at" timestamptz NOT NULL DEFAULT now()
      );
    `);

    // Seed system roles dasar (F02 Dynamic RBAC)
    this.addSql(`
      INSERT INTO "roles" ("name", "display_name", "description", "is_system")
      VALUES
        ('owner', 'Pemilik Kost', 'Akses penuh lintas seluruh gedung dan pengaturan sistem', true),
        ('admin', 'Pengelola Gedung', 'Pengelola operasional harian pada gedung yang ditugaskan', true),
        ('resident', 'Penghuni', 'Penghuni atau calon penghuni pada gedung terkait', true)
      ON CONFLICT ("name") DO NOTHING;
    `);
  }

  override async down(): Promise<void> {
    this.addSql('DROP TABLE IF EXISTS "building_settings";');
    this.addSql('DROP TABLE IF EXISTS "buildings";');
    this.addSql('DROP TABLE IF EXISTS "role_permissions";');
    this.addSql('DROP TABLE IF EXISTS "user_roles";');
    this.addSql('DROP TABLE IF EXISTS "permissions";');
    this.addSql('DROP TABLE IF EXISTS "roles";');
    this.addSql('DROP TABLE IF EXISTS "user_profiles";');
    this.addSql('DROP TABLE IF EXISTS "users";');
  }
}
