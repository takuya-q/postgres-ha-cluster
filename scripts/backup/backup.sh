#!/bin/bash
set -e
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
BACKUP_FILE="/tmp/backup_${TIMESTAMP}.sql.gz"
PGPASSWORD="${POSTGRES_PASSWORD}" pg_dump -h "${POSTGRES_HOST}" -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" | gzip > "${BACKUP_FILE}"
mc alias set myminio http://minio:9000 "backup_user" "backup_password" > /dev/null
mc cp "${BACKUP_FILE}" "myminio/${BUCKET_BACKUP_NAME}/backup_${TIMESTAMP}.sql.gz"
FILES=$(mc ls "myminio/${BUCKET_BACKUP_NAME}" | grep "\.sql\.gz$" | awk '{print $NF}' | sort)
COUNT=$(echo "$FILES" | wc -l)
if [ "$COUNT" -gt "${BACKUP_RETENTION_COUNT}" ]; then
    FILES_TO_DELETE=$((COUNT - BACKUP_RETENTION_COUNT)) 
    echo "$FILES" | head -n "$FILES_TO_DELETE" | while read -r f; do
        mc rm "myminio/${BUCKET_BACKUP_NAME}/$f"
    done
fi
BACKUP_SIZE=$(stat -c%s "${BACKUP_FILE}")
CURRENT_TIME=$(date +%s)
cat <<EOF | curl -s --data-binary @- http://pushgateway:9091/metrics/job/postgres_backup
backup_last_time_seconds $CURRENT_TIME
backup_size_bytes $BACKUP_SIZE
EOF
rm "${BACKUP_FILE}"
