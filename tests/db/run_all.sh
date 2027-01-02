#!/usr/bin/env bash
# Menjalankan seluruh migrasi, seed, dan uji database MG'S EO pada PostgreSQL biasa (lokal/Docker).
# Setiap uji berjalan di database baru yang bersih.
#
# Pemakaian (contoh PostgreSQL 17 lokal):
#   PGHOST=localhost PGPORT=5432 PGUSER=postgres PGPASSWORD=pw ./tests/db/run_all.sh
#
# Stub (schema auth, storage, dan riwayat migrasi) hanya untuk PostgreSQL biasa.
# Supabase sudah menyediakannya.
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
MIG="$ROOT/supabase/migrations"
SEED="$ROOT/supabase/seed.sql"
TESTS="$ROOT/tests/db"
STUBS="$TESTS/stubs"
LOGDIR="${LOGDIR:-/tmp/mgs_db_logs}"
mkdir -p "$LOGDIR"
echo "Koneksi: user=${PGUSER:-<default OS user>} host=${PGHOST:-<default>} port=${PGPORT:-<default>}"

# Urutan stub wajib: auth, storage, lalu riwayat migrasi (sebelum migrasi pertama).
STUB_FILES=(
  "$STUBS/00_auth_stub.sql"
  "$STUBS/00b_storage_stub.sql"
  "$STUBS/00c_migrations_stub.sql"
)

fail=0

# Membuat database baru lalu menjalankan file SQL berurutan. Berhenti di error pertama.
build_db() {
  local db="$1"; shift
  psql -X -q -d postgres -c "DROP DATABASE IF EXISTS \"$db\"" -c "CREATE DATABASE \"$db\"" || return 1
  # Samakan search_path dengan Supabase agar error tipe tanpa schema tertangkap di lokal.
  psql -X -q -d postgres -c "ALTER DATABASE \"$db\" SET search_path = \"\$user\", public, extensions" || return 1
  for f in "$@"; do
    if ! psql -X -q -v ON_ERROR_STOP=1 -d "$db" -f "$f" > "$LOGDIR/build_$(basename "$f").log" 2>&1; then
      echo "GAGAL membangun: $f (lihat $LOGDIR/build_$(basename "$f").log)"
      return 1
    fi
  done
}

echo "== 1. Migrasi + seed (uji bangun)"
if build_db mgs_build "${STUB_FILES[@]}" "$MIG"/*.sql "$SEED"; then
  echo "   OK: semua migrasi dan seed berhasil"
else
  echo "   MIGRASI GAGAL"; exit 1
fi

# Setiap uji dijalankan di database bersih dengan urutan yang sama.
# Catatan: uji tidak memakai ON_ERROR_STOP, jadi psql tetap exit 0 walaupun ada SQL error.
# Karena itu gerbang utama adalah hitungan ERROR mentah di log.
run_test() {
  local name="$1" file="$2"
  if [ ! -f "$file" ]; then
    echo "== $name: FILE TIDAK ADA: $file"; fail=1; return
  fi
  build_db "mgs_$name" "${STUB_FILES[@]}" "$MIG"/*.sql "$SEED" || { fail=1; return; }
  if ! psql -X -q -d "mgs_$name" -f "$file" > "$LOGDIR/$name.log" 2>&1; then
    echo "== $name: psql keluar dengan error (lihat $LOGDIR/$name.log)"
    # 0001 sengaja memicu error; jangan dihitung sebagai kegagalan di sini
    [ "$name" = "0001" ] || { fail=1; return; }
  fi
  local nfail npass nerr
  nfail=$(grep -c 'NOTICE:  FAIL' "$LOGDIR/$name.log")
  npass=$(grep -c 'NOTICE:  PASS' "$LOGDIR/$name.log")
  nerr=$(grep -c 'ERROR:' "$LOGDIR/$name.log")
  if [ "$name" = "0001" ]; then
    # 0001 menguji lewat error yang disengaja: 12 error dari 11 label EXPECT FAIL
    # (kasus append-only menghasilkan dua error: update dan delete).
    echo "== $name: ERROR disengaja=$nerr (diharapkan 12) (log: $LOGDIR/$name.log)"
    [ "$nerr" -eq 12 ] || fail=1
  else
    echo "== $name: PASS=$npass FAIL=$nfail ERROR mentah=$nerr (log: $LOGDIR/$name.log)"
    if [ "$npass" -eq 0 ] && [ "$nfail" -eq 0 ]; then
      # Tidak ada satu pun hasil harness: uji tidak berjalan. Jangan dianggap lulus.
      echo "   HARNESS TIDAK BERJALAN. Error pertama di log:"
      grep -m 5 'ERROR' "$LOGDIR/$name.log" | sed 's/^/   /'
      fail=1
    fi
    [ "$nfail" -eq 0 ] || fail=1
    # Gerbang baru: error mentah di luar harness tidak boleh lolos diam-diam.
    if [ "$nerr" -ne 0 ]; then
      echo "   ERROR MENTAH di luar harness: $nerr baris. Error pertama:"
      grep -m 5 'ERROR:' "$LOGDIR/$name.log" | sed 's/^/   /'
      fail=1
    fi
  fi
}

run_test 0001 "$TESTS/0001_schema_test.sql"
run_test 0002 "$TESTS/0002_rls_test.sql"
run_test 0003 "$TESTS/0003_storage_ratelimit_test.sql"
run_test 0004 "$TESTS/0004_payment_rpc_test.sql"
run_test 0005 "$TESTS/0005_fee_replacement_test.sql"

if [ "$fail" -eq 0 ]; then echo "SEMUA LOLOS"; else echo "ADA KEGAGALAN"; fi
exit "$fail"