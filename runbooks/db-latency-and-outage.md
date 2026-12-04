# Incident Runbook: MySQL Latency & Connection Saturation

## 1. Immediate Triage
1. Check host CPU, memory, disk I/O (`iostat -xz 1`), and network reachability to the database port (`3306`).
2. Inspect active connections and slow queries (`SHOW FULL PROCESSLIST;` and slow query log).
3. Check application logs for connection pool timeouts or lock wait errors.

## 2. Mitigation Steps
- Terminate stuck/blocking sessions only after verifying transaction impact (`KILL <process_id>;`).
- Scale read capacity or add missing indexes on hot query predicates if read load is driving CPU/I/O spikes.
- If a bad deployment caused query spikes, roll back the application release first while stabilizing the database.

## 3. Post-Incident Follow-Up
- Record root cause, timeline, customer impact, and permanent preventive actions (query tuning, connection pooling limits, or alerts).
