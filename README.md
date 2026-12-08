# MySQL Backup & Incident Triage Toolkit

A Bash-based operations toolkit containing a compressed, retention-managed MySQL backup script and a structured runbook for database latency and outage triage.

> **Project classification:** Independent technical lab/toolkit. The repository demonstrates backup scripting and diagnostic thinking; it does not claim measured production recovery objectives or a tested disaster-recovery service.

## Engineering objectives

- Create compressed logical backups of a configured MySQL database.
- Apply a configurable retention window to local backup artifacts.
- Use a transaction-consistent dump mode for InnoDB workloads.
- Provide a repeatable diagnostic sequence for database latency and outage symptoms.

## Backup configuration

Configure the environment for a test database:

```bash
export DB_HOST="127.0.0.1"
export DB_USER="app_user"
export DB_PASSWORD="your_password"
export DB_NAME="app_db"
export BACKUP_DIR="./backups"
export RETENTION_DAYS="7"
```

Run the backup script:

```bash
bash scripts/backup-mysql.sh
```

Use a dedicated least-privilege database account for backups. Do not commit credentials or real database dumps to the repository.

## Backup design considerations

### Transaction consistency
The script uses `--single-transaction`, which provides a consistent snapshot for InnoDB tables without locking out writes in the normal supported case. DDL activity and non-transactional tables require separate consideration.

### Credential handling
The README documents passing credentials through `MYSQL_PWD` rather than embedding a plain-text password in command-line arguments. Environment variables still have exposure risks; prefer a protected option file or secrets manager for a production-grade workflow.

### Retention
Retention limits local backup accumulation. Retention alone does not provide off-host durability, immutability or recoverability. A mature backup strategy needs protected off-site copies, encryption, monitoring and restore verification.

## Database triage runbook

For a latency or outage symptom, follow a structured sequence:

1. Establish scope: affected application paths, database endpoint and approximate onset.
2. Check database reachability and current connection pressure.
3. Inspect active sessions and long-running statements.
4. Review slow-query evidence and execution plans before changing indexes.
5. Check for lock waits and transaction contention.
6. Correlate database observations with application errors and host resource signals.
7. Record the hypothesis, evidence, mitigation and follow-up action.

Avoid reflexively increasing connection limits or restarting services before identifying the bottleneck.

## Validation and recoverability checklist

- Run the script against a disposable database and verify the archive is created.
- Confirm retention behaviour using clearly disposable test files.
- Inspect archive integrity before relying on a backup.
- Perform a restore test into an isolated database and compare expected schema/data.
- Record backup duration and restore duration if establishing recovery objectives.

A successful dump command is not proof of recoverability. Restore testing is the key next validation step.

## Current scope and next engineering increments

The repository currently describes a compressed MySQL backup script and a triage runbook. Automated restore drills, object-storage replication, encryption-at-rest, integrity manifests, alerting and measured RPO/RTO are possible extensions, not existing claims.

## Repository

https://github.com/ppsudipta/mysql-backup-triage-toolkit
