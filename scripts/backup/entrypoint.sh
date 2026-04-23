#!/bin/bash
printenv | sed 's/^\([^=]*\)=\(.*\)$/export \1="\2"/g' > /app/env.sh
echo "*/$BACKUP_INTERVAL * * * * . /app/env.sh && /app/backup.sh > /proc/1/fd/1 2>&1" > /etc/crontabs/root
exec crond -f
