# MySQL Backup & Incident Triage Toolkit

Contains a compressed, retention-managed MySQL backup script and a structured incident response runbook for database latency and outages.

## Backup Usage
```bash
export DB_HOST="127.0.0.1"
export DB_USER="app_user"
export DB_PASSWORD="your_password"
export DB_NAME="app_db"
export BACKUP_DIR="./backups"
export RETENTION_DAYS="7"

bash scripts/backup-mysql.sh
```

## Interview Talking Points & Troubleshooting
- **Consistent Snapshots**: `--single-transaction` provides a consistent snapshot for InnoDB tables without locking out writes.
- **Credential Hygiene**: Passing credentials via `MYSQL_PWD` avoids putting plain-text passwords in command-line arguments visible in `ps`.
