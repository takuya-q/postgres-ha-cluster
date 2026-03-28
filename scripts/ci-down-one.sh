#!/bin/bash
set -e
migrate -path /migrations -database "$TEST_DB_URL" down 1
