#!/bin/sh
# Runs every test against a throwaway PostgreSQL in Docker, on a port of its own. It never touches
# a database you already have. Extra arguments go to `blood test`.
#
# Usage: sh scripts/test.sh [blood test arguments]
set -eu

cd "$(dirname "$0")/.."
name="blood-server-test-$$"
trap 'docker rm -f "$name" >/dev/null 2>&1 || true' EXIT INT TERM

docker run -d --name "$name" -e POSTGRES_PASSWORD=test -p 127.0.0.1::5432 --tmpfs /var/lib/postgresql postgres:18-alpine >/dev/null
port=$(docker port "$name" 5432/tcp | head -n 1 | sed 's/.*://')
tries=0
until docker exec "$name" pg_isready -h 127.0.0.1 -U postgres >/dev/null 2>&1; do
    tries=$((tries + 1))
    if [ "$tries" -ge 60 ]; then
        echo "PostgreSQL didn't start within 60 seconds." >&2
        exit 1
    fi
    sleep 1
done

TEST_DATABASE_URL="postgres://postgres:test@127.0.0.1:$port/postgres" blood test "$@"
