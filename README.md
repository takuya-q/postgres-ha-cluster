# High-Availability PostgreSQL Cluster & Observability Platform

Production-style relational database infrastructure for a multi-branch healthcare ERP system, engineered around **3NF schema design**, **Patroni + etcd + HAProxy automated failover**, **S3-compatible backup automation (MinIO)**, **Prometheus/Grafana observability**, and **benchmark-driven SQL query optimization**.

---

## Architecture

```text
                        +----------------------------+
                        |   Clients / Applications   |
                        +-------------+--------------+
                                      | :5432
                                      v
                        +----------------------------+
                        |          HAProxy           |
                        |   Layer-7 Health Checks    |
                        |    (GET /primary :8008)    |
                        +-------------+--------------+
                                      |
                    +-----------------+-----------------+
                    |                                   |
                    v                                   v
      +---------------------------+       +---------------------------+
      |   Patroni Node 1 (5432)   |       |   Patroni Node 2 (5432)   |
      |   PostgreSQL Primary      |------>|   PostgreSQL Sync/Async   |
      +-------------+-------------+  WAL  +-------------+-------------+
                    |                                   |
                    +-----------------+-----------------+
                                      |
                                      v
                        +----------------------------+
                        |        etcd (v3.5)         |
                        |   Distributed Consensus &  |
                        |     Leader Lease Locks     |
                        +----------------------------+

   Observability & Backup Sidecars:
   [HAProxy] ---> [Postgres Exporter] ---> [Prometheus] ---> [Grafana Dashboards]
   [HAProxy] ---> [Cron Backup Worker] --> [MinIO (S3)] & [Prometheus Pushgateway]
```

---

## Key Capabilities & Measured Results

* **Automated High Availability (`~11s` RTO):** Dual-node PostgreSQL cluster managed by **Patroni** and **etcd** behind **HAProxy**. Under a simulated hard crash of the primary node (`docker stop`), leader election, replica promotion, and transparent client rerouting complete in **11–12 seconds** without manual intervention (see [FAILOVER.md](FAILOVER.md)).
* **Benchmark-Driven SQL Optimization (`5.3x` QPS increase):**
  * Replaced 6-table runtime OLAP joins (`branch_revenue_by_category`) with a pre-aggregated Materialized View (`mv_branch_revenue`), cutting **P95 latency by `4.3x` (`4.72 ms` -> `1.10 ms`)**, **P50 latency by `7.1x` (`3.79 ms` -> `0.54 ms`)**, and scaling throughput from **`950 QPS` to `5,052 QPS`** (`concurrency=4`, `200` iterations x `3` repeats).
  * Eliminated full-table sequential scans (`Seq Scan` -> `Index Scan`) on `appointment` lookups via functional and composite B-Tree indexes (`idx_appointment_employee_date`, `idx_appointment_patient_time`), increasing throughput by **`+40%` (`3,667 QPS` -> `5,140 QPS`)**.
* **Automated S3 Backups & Retention:** Scheduled `pg_dump` worker streams compressed backups into **MinIO** under least-privilege IAM bucket policies, enforces rolling retention (`BACKUP_RETENTION_COUNT`), and pushes job telemetry to **Prometheus Pushgateway**.
* **Full-Stack Observability:** Pre-provisioned **Grafana** dashboards (`postgres.json`, `minio.json`, `backup.json`) scraping `postgres_exporter`, MinIO metrics, and backup Pushgateway series via **Prometheus**.
* **Versioned Schema & Reproducible Seeding:** 9 reversible (`up`/`down`) SQL migrations implementing a strict **Third Normal Form (3NF)** domain model (multi-branch clinics, staff M:N assignments, visits, immutable historical invoice pricing, and per-branch inventory).

---

## Repository Structure

```text
├── docker-compose.yml          # Full 11-service HA, backup, and monitoring stack
├── Dockerfile.migrator         # Schema migration & synthetic workload seeder image
├── schema.dbml                 # Complete 3NF relational schema (DBML)
├── migrations/                 # 000001..000009 reversible up/down SQL migrations
├── seeds/                      # Parametric synthetic dataset generator
├── postgres_ha/                # Patroni image, patroni.yml, and HAProxy L7 routing config
├── scripts/                    # Automated S3 backup worker, restore script, entrypoint
├── monitoring/                 # Prometheus config + provisioned Grafana dashboards
├── pgcompare.yaml              # Automated before/after query benchmark specification
├── queries_before.sql          # Baseline OLTP/OLAP SQL workload
├── queries_after.sql           # Optimized SQL workload
├── report.html                 # Interactive pgcompare execution plan & latency report
└── FAILOVER.md                 # Incident log & RTO verification of primary node failure
```

---

## Quick Start

### 1. Configure Environment
```bash
cp .env.example .env
```

### 2. Launch Cluster, Backups & Monitoring
```bash
docker compose up -d --build
```

* **PostgreSQL (via HAProxy):** `localhost:5432`
* **HAProxy Stats UI:** `http://localhost:7000`
* **Grafana Dashboards:** `http://localhost:3000` (`admin` / `admin`)
* **Prometheus:** `http://localhost:9090`
* **MinIO Console:** `http://localhost:9005`

### 3. Verify Cluster Topology
```bash
docker exec -it dental_patroni1 patronictl -c /etc/patroni/patroni.yml list
```
