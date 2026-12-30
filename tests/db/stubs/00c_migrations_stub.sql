-- Hanya untuk pengujian lokal: meniru tabel riwayat migrasi yang di prod dibuat manual.
create schema if not exists supabase_migrations;
create table if not exists supabase_migrations.schema_migrations (
  version    text primary key,
  statements text[],
  name       text
);