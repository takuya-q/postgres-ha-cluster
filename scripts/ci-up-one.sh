#!/bin/bash
set -e
FILEPATH=$1
FILENAME=$(basename "$FILEPATH")
VERSION=$(echo "$FILENAME" | cut -d'_' -f1 | sed 's/^0*//')
migrate -path /migrations -database "$TEST_DB_URL" goto "$VERSION"
