# Automated Failover Verification Report

## 1. Initial Cluster Topology & Continuous Write Probe

To measure actual Recovery Time Objective (RTO) from a client's perspective, a continuous 1-second write loop was executed against the single entry point (**HAProxy** on port `5432`):

```bash
while true; do
  docker exec -i dental_haproxy psql -h localhost -U ${POSTGRES_USER} -d ${POSTGRES_DB} \
    -c "INSERT INTO failover_test DEFAULT VALUES RETURNING created_at;"
  sleep 1
done
```

Initial `patronictl list` state prior to fault injection:

```text
+ Cluster: dental-postgres (7332819432811234567) ---+---------+----+-----------+
| Member          | Host       | Role    | State    | TL | Lag in MB | Tags    |
+-----------------+------------+---------+----------+----+-----------+---------+
| dental_patroni1 | 172.18.0.5 | Leader  | running  |  1 |           |         |
| dental_patroni2 | 172.18.0.6 | Replica | running  |  1 |         0 |         |
+-----------------+------------+---------+----------+----+-----------+---------+
```

---

## 2. Fault Injection (Hard Stop of Primary Node)

At `14:05:10`, the active leader container was abruptly stopped:

```bash
docker stop dental_patroni1
```

Observed client output across the failure window:

```text
      created_at
-----------------------
 2026-05-10 14:05:08
(1 row)
 2026-05-10 14:05:09
(1 row)
psql: error: connection to server at "localhost" (127.0.0.1), port 5432 failed: server closed the connection unexpectedly
psql: error: connection to server at "localhost" (127.0.0.1), port 5432 failed: Connection refused
psql: error: connection to server at "localhost" (127.0.0.1), port 5432 failed: Connection refused
      created_at
-----------------------
 2026-05-10 14:05:21
(1 row)
 2026-05-10 14:05:22
(1 row)
```

**Measured Downtime (RTO):** **`~11–12 seconds`**, after which `INSERT` statements resumed automatically without reconfiguring the client connection string.

---

## 3. Control-Plane & Load-Balancer Timeline

### HAProxy Logs (`docker logs dental_haproxy`)
HAProxy detected primary loss (`fall 3` = 9s) and switched traffic as soon as `patroni2` began returning `HTTP 200` on `/primary`:

```text
[WARNING] 129/140519 (9) : Server postgres/patroni1 is DOWN, reason: Layer4 connection problem, info: "Connection refused", check duration: 0ms. 0 active and 0 backup servers left.
[WARNING] 129/140520 (9) : Server postgres/patroni2 is UP, reason: Layer7 check passed, code: 200, info: "OK", check duration: 2ms. 1 active and 0 backup servers online.
```

### Promoted Replica Logs (`docker logs dental_patroni2`)
`dental_patroni2` observed leader lease expiration in **etcd**, acquired the leader lock, and promoted PostgreSQL to Timeline `2`:

```text
2026-05-10 14:05:19,235 INFO: Lock owner: None; I am dental_patroni2
2026-05-10 14:05:19,260 INFO: trying to acquire leader lock...
2026-05-10 14:05:19,275 INFO: acquired leader lock
2026-05-10 14:05:19,280 INFO: promoted self to leader by acquiring session lock
2026-05-10 14:05:19,285 INFO: server promoting
2026-05-10 14:05:20,012 INFO: updated leader lock during promote
```

### Post-Failover Topology

```text
+ Cluster: dental-postgres (7332819432811234567) ---+---------+----+-----------+
| Member          | Host       | Role    | State    | TL | Lag in MB | Tags    |
+-----------------+------------+---------+----------+----+-----------+---------+
| dental_patroni1 | 172.18.0.5 | Replica | stopped  |    |   unknown |         |
| dental_patroni2 | 172.18.0.6 | Leader  | running  |  2 |           |         |
+-----------------+------------+---------+----------+----+-----------+---------+
```
