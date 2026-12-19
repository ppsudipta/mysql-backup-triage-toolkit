#!/usr/bin/env bash
set -euo pipefail
dir="${1:?Usage: verify-backup.sh BACKUP_SET}"
cd -- "$dir"
base="$(basename "$PWD")"
[[ "$base" =~ ^[A-Za-z0-9_]+-[0-9]{8}T[0-9]{6}Z$ ]] || exit 2
sha256sum -c -- "$base.sql.gz.sha256"
gzip -t -- "$base.sql.gz"
