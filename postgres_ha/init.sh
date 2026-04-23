#!/bin/bash
set -e
ADMIN_USER="dental_admin"
export PGPASSWORD="dental_pass"

echo "Running post_bootstrap as $ADMIN_USER..."
until psql -U "$ADMIN_USER" -d postgres -c '\q'; do
  echo "Waiting for postgres..."
  sleep 1
done
echo "Creating database and exporter user..."
psql -U "$ADMIN_USER" -d postgres -c "CREATE DATABASE dental_clinic;" || true
psql -U "$ADMIN_USER" -d postgres -c "CREATE USER postgres_exporter WITH SUPERUSER PASSWORD '12345';" || true
echo "Post_bootstrap completed successfully!"