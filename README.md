# MySQL Backup & Incident Recovery Toolkit

Operational backup automation with transaction-consistent logical dumps, concurrency protection, atomic backup publication, SHA-256 integrity manifests and controlled retention.

## Run on Linux
Create a protected MySQL client option file outside the repository with approved host, backup user and password; use TLS options appropriate to your environment. Set file permissions to 0600.
```sh
export MYSQL_DEFAULTS_FILE=/secure/mysql-backup.cnf
export DB_NAME=app_db BACKUP_DIR=/dedicated/backups RETENTION_DAYS=7
bash scripts/backup-mysql.sh
bash scripts/verify-backup.sh /dedicated/backups/DB-TIMESTAMP
```

The script serializes runs using flock, writes to a private temporary directory, checks gzip, generates a checksum and atomically renames the backup set. A failed dump leaves no published backup. Pruning is restricted to matching complete sets in the dedicated backup directory. Local backups alone are not disaster recovery.

## Restore drill
Verify the backup, then restore into an isolated disposable MySQL instance using a separately approved client configuration and empty database. Inspect table counts and application invariants. Never use an unreviewed production target.
```sh
gzip -dc /path/to/verified.sql.gz | mysql --defaults-extra-file=/secure/isolated-restore.cnf restored_fixture
```

## Incident handling
See [database triage runbook](runbooks/db-latency-and-outage.md). Establish scope, inspect connection saturation and lock waits, and confirm service health before mitigation. Record restore duration and validated recovery point during drills; do not infer RPO/RTO from dump success.

## Validation and adoption
The shell test injects a failing dump and verifies successful backup integrity and corruption rejection. CI also configures a disposable MySQL backup/restore integration test with fixture verification. Production restoration, offsite encryption/immutability, alerting and organization-specific retention are release gates before production adoption.

[Operations and release contract](docs/operations.md) · [Validation workflow](.github/workflows/validate.yml)
