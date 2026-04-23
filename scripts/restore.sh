#!/bin/bash
set -e
LATEST_BACKUP=$(docker exec dental_backup_worker bash -c "mc ls myminio/\$BUCKET_BACKUP_NAME/ | grep '\.sql\.gz$' | tail -n 1 | awk '{print \$NF}'")
if [ -z "$LATEST_BACKUP" ]; then
    echo "Бэкапы не найдены в хранилище"
    exit 1
fi
docker exec dental_backup_worker bash -c "mc cp myminio/\$BUCKET_BACKUP_NAME/$LATEST_BACKUP /tmp/$LATEST_BACKUP"
docker exec dental_backup_worker bash -c "zcat /tmp/$LATEST_BACKUP | PGPASSWORD=\$POSTGRES_PASSWORD psql -h \$POSTGRES_HOST -U \$POSTGRES_USER -d \$POSTGRES_DB"
docker exec dental_backup_worker bash -c "rm /tmp/$LATEST_BACKUP"
