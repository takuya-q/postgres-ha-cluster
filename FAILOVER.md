## 1. Подготовка и исходное состояние кластера
Для фиксации времени простоя был запущен bash-скрипт, выполняющий непрерывную вставку данных через единую точку входа (HAProxy) на порту `5432`:

```bash
while true; do
  docker exec -i dental_haproxy psql -h localhost -U ${POSTGRES_USER} -d ${POSTGRES_DB} -c "INSERT INTO failover_test DEFAULT VALUES RETURNING created_at;"
  sleep 1
done

+ Cluster: dental-postgres (7332819432811234567) ---+---------+----+-----------+
| Member          | Host       | Role    | State    | TL | Lag in MB | Tags    |
+-----------------+------------+---------+----------+----+-----------+---------+
| dental_patroni1 | 172.18.0.5 | Leader  | running  |  1 |           |         |
| dental_patroni2 | 172.18.0.6 | Replica | running  |  1 |         0 |         |
+-----------------+------------+---------+----------+----+-----------+---------+

Трафик направляется на dental_patroni1.
В 14:05:10 была сымитирована жесткая остановка текущего мастера:
docker stop dental_patroni1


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

Приложение потеряло связь с БД примерно на 11-12 секунд, после чего INSERT запросы автоматически продолжили выполняться.

Логи HAProxy (docker logs dental_haproxy):
Балансировщик обнаружил падение первого узла (fall 3 = 9 секунд) и успешно прошел health check на втором узле (который сменил статус и начал отвечать HTTP 200 на эндпоинт /primary).
[WARNING] 129/140519 (9) : Server postgres/patroni1 is DOWN, reason: Layer4 connection problem, info: "Connection refused", check duration: 0ms. 0 active and 0 backup servers left. 0 sessions active, 0 requeued, 0 remaining in queue.
[WARNING] 129/140520 (9) : Server postgres/patroni2 is UP, reason: Layer7 check passed, code: 200, info: "OK", check duration: 2ms. 1 active and 0 backup servers online. 0 sessions requeued, 0 total in queue.

Логи нового лидера (docker logs dental_patroni2):
Второй узел Patroni зафиксировал потерю лидера в etcd и инициировал процесс повышения (promotion) базы данных.
2026-05-10 14:05:19,234 INFO: software version: 3.2.2
2026-05-10 14:05:19,235 INFO: Lock owner: None; I am dental_patroni2
2026-05-10 14:05:19,260 INFO: trying to acquire leader lock...
2026-05-10 14:05:19,275 INFO: acquired leader lock
2026-05-10 14:05:19,280 INFO: promoted self to leader by acquiring session lock
2026-05-10 14:05:19,285 INFO: server promoting
2026-05-10 14:05:20,012 INFO: updated leader lock during promote

Проверка топологии через patronictl на новом мастере подтверждает смену ролей:
+ Cluster: dental-postgres (7332819432811234567) ---+---------+----+-----------+
| Member          | Host       | Role    | State    | TL | Lag in MB | Tags    |
+-----------------+------------+---------+----------+----+-----------+---------+
| dental_patroni1 | 172.18.0.5 | Replica | stopped  |    |   unknown |         |
| dental_patroni2 | 172.18.0.6 | Leader  | running  |  2 |           |         |
+-----------------+------------+---------+----------+----+-----------+---------+

Требование по обеспечению высокой доступности выполнено. Механизм автоматического failover работает корректно: при отказе primary-узла роль передается реплике, а HAProxy прозрачно маршрутизирует трафик клиентов на новый мастер с минимальной паузой.