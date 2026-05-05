#!/bin/bash
set -e
export  MAIN_DB_URL="postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@${POSTGRES_HOST}:5432/${POSTGRES_DB}?sslmode=disable"
export TEST_DB_URL="postgres://${POSTGRES_USER}:${POSTGRES_PASSWORD}@${POSTGRES_HOST}:5432/${POSTGRES_DB}_test?sslmode=disable"
PGPASSWORD=${POSTGRES_PASSWORD} psql -h ${POSTGRES_HOST} -U ${POSTGRES_USER} -d postgres -c "DROP DATABASE IF EXISTS ${POSTGRES_DB}_test;"
PGPASSWORD=${POSTGRES_PASSWORD} psql -h ${POSTGRES_HOST} -U ${POSTGRES_USER} -d postgres -c "CREATE DATABASE ${POSTGRES_DB}_test;"
PGPASSWORD=${POSTGRES_PASSWORD} psql -h ${POSTGRES_HOST} -U ${POSTGRES_USER} -d postgres -c "CREATE USER postgres_exporter WITH PASSWORD '12345';" || true
PGPASSWORD=${POSTGRES_PASSWORD} psql -h ${POSTGRES_HOST} -U ${POSTGRES_USER} -d postgres -c "GRANT pg_monitor TO postgres_exporter;"
seqwall staircase --postgres-url "$TEST_DB_URL" --migrations-path /migrations --migrations-extension .up.sql --upgrade "/scripts/ci-up-one.sh {current_migration}" --downgrade "/scripts/ci-down-one.sh {current_migration}"
if [ -z "$MIGRATION_VERSION" ]; then
  migrate -path /migrations -database "$MAIN_DB_URL" up || true
else
  migrate -path /migrations -database "$MAIN_DB_URL" goto "$MIGRATION_VERSION" || true
fi
if [ "$APP_ENV" != "prod" ]; then
  PGPASSWORD=${POSTGRES_PASSWORD} psql -h ${POSTGRES_HOST} -U ${POSTGRES_USER} -d ${POSTGRES_DB} -c "set app.seed_count = '${SEED_COUNT:-1}';" -f /seeds/01_seed_data.sql -c "ANALYZE;" -c "DO \$\$ BEGIN IF EXISTS (SELECT FROM pg_matviews WHERE matviewname = 'mv_branch_revenue') THEN REFRESH MATERIALIZED VIEW mv_branch_revenue; END IF; END \$\$;"
else
  echo "Среда PROD"
fi
