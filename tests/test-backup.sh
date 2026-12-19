#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
mkdir "$temp/bin"
printf '[client]\nuser=example\n' > "$temp/client.cnf"
chmod 600 "$temp/client.cnf"
cat > "$temp/bin/mysqldump" <<'MOCK'
#!/usr/bin/env bash
printf 'CREATE TABLE health (id INT);\n'
exit "${FAIL_DUMP:-0}"
MOCK
chmod +x "$temp/bin/mysqldump"
export PATH="$temp/bin:$PATH" MYSQL_DEFAULTS_FILE="$temp/client.cnf" DB_NAME=fixture BACKUP_DIR="$temp/backups"
export FAIL_DUMP=1
if bash "$root/scripts/backup-mysql.sh"; then exit 1; fi
test -z "$(find "$BACKUP_DIR" -mindepth 1 -type d -print)"
export FAIL_DUMP=0
bash "$root/scripts/backup-mysql.sh"
setdir="$(find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d)"
bash "$root/scripts/verify-backup.sh" "$setdir"
echo broken >> "$(find "$setdir" -name '*.sql.gz')"
if bash "$root/scripts/verify-backup.sh" "$setdir"; then exit 1; fi
echo "Backup failure, success, integrity and corruption cases passed."
