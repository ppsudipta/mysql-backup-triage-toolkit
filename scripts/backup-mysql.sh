#!/usr/bin/env bash
set -euo pipefail

: "${DB_HOST:?Set DB_HOST environment variable}"
: "${DB_USER:?Set DB_USER environment variable}"
: "${DB_PASSWORD:?Set DB_PASSWORD environment variable}"
: "${DB_NAME:?Set DB_NAME environment variable}"

BACKUP_DIR="${BACKUP_DIR:-./backups}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
ARCHIVE_PATH="${BACKUP_DIR}/${DB_NAME}_${TIMESTAMP}.sql.gz"

mkdir -p "$BACKUP_DIR"

MYSQL_PWD="$DB_PASSWORD" mysqldump   -h "$DB_HOST"   -u "$DB_USER"   --single-transaction   --routines   --triggers   --quick   "$DB_NAME" | gzip > "$ARCHIVE_PATH"

find "$BACKUP_DIR" -type f -name "${DB_NAME}_*.sql.gz" -mtime +"$RETENTION_DAYS" -delete

echo "Completed backup: $ARCHIVE_PATH"
