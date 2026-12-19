#!/usr/bin/env bash
set -euo pipefail
umask 077
: "${MYSQL_DEFAULTS_FILE:?Provide a protected MySQL client option file}"
: "${DB_NAME:?Set DB_NAME}"
[[ "$DB_NAME" =~ ^[A-Za-z0-9_]+$ ]] || { echo "Invalid database name" >&2; exit 2; }
[[ -f "$MYSQL_DEFAULTS_FILE" && -r "$MYSQL_DEFAULTS_FILE" ]] || exit 2
BACKUP_DIR="${BACKUP_DIR:-./backups}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
[[ "$RETENTION_DAYS" =~ ^[1-9][0-9]{0,3}$ ]] || exit 2
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"
exec 9>"$BACKUP_DIR/.backup.lock"
flock -n 9 || { echo "Backup already running" >&2; exit 1; }
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
tmp="$(mktemp -d "$BACKUP_DIR/.partial.XXXXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT
archive="$DB_NAME-$stamp.sql.gz"
mysqldump --defaults-extra-file="$MYSQL_DEFAULTS_FILE" --single-transaction --quick --routines --triggers "$DB_NAME" | gzip > "$tmp/$archive"
gzip -t "$tmp/$archive"
(cd "$tmp" && sha256sum "$archive" > "$archive.sha256")
final="$BACKUP_DIR/$DB_NAME-$stamp"
[[ ! -e "$final" ]] || { echo "Backup already exists" >&2; exit 1; }
mv -T -- "$tmp" "$final"
# Prune only complete matching backup sets in this dedicated directory.
while IFS= read -r -d '' old; do
  base="$(basename "$old")"
  if [[ "$base" =~ ^${DB_NAME}-[0-9]{8}T[0-9]{6}Z$ && -f "$old/$base.sql.gz" && -f "$old/$base.sql.gz.sha256" ]]; then
    rm -- "$old/$base.sql.gz" "$old/$base.sql.gz.sha256"
    rmdir -- "$old" || true
  fi
done < <(find "$BACKUP_DIR" -mindepth 1 -maxdepth 1 -type d -mtime "+$RETENTION_DAYS" -print0)
printf 'Backup completed: %s\n' "$final"
