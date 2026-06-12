#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SCRIPT="$ROOT/bin/mssql-local"
RUN_ID="mssql-local-test-$$"
SOURCE_CONTAINER="${RUN_ID}-source"
TEST_ALIAS="integration-$$"
TEST_STATE="$(mktemp -d)"
BACKUP_HOST="$TEST_STATE/source.bak"
PASSWORD="LocalMssql!2026"

cleanup() {
  MSSQL_LOCAL_STATE_DIR="$TEST_STATE/state" \
    "$SCRIPT" destroy "$TEST_ALIAS" >/dev/null 2>&1 || true
  docker rm -f "$SOURCE_CONTAINER" >/dev/null 2>&1 || true
  rm -rf "$TEST_STATE"
}
trap cleanup EXIT

wait_for_sql() {
  local container="$1"
  for _ in $(seq 1 90); do
    if docker exec "$container" /opt/mssql-tools18/bin/sqlcmd \
      -S localhost -U sa -P "$PASSWORD" -C -b -Q 'SELECT 1' >/dev/null 2>&1; then
      return
    fi
    sleep 2
  done
  docker logs "$container" >&2
  return 1
}

docker run -d \
  --name "$SOURCE_CONTAINER" \
  --platform "${MSSQL_LOCAL_PLATFORM:-linux/amd64}" \
  -e ACCEPT_EULA=Y \
  -e MSSQL_PID=Developer \
  -e MSSQL_SA_PASSWORD="$PASSWORD" \
  mcr.microsoft.com/mssql/server:2022-latest >/dev/null
wait_for_sql "$SOURCE_CONTAINER"

docker exec "$SOURCE_CONTAINER" /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "$PASSWORD" -C -b -Q "
CREATE DATABASE SourceDb;
ALTER DATABASE SourceDb SET RECOVERY SIMPLE;
BACKUP DATABASE SourceDb TO DISK=N'/var/opt/mssql/source.bak' WITH INIT;
"
docker cp "$SOURCE_CONTAINER:/var/opt/mssql/source.bak" "$BACKUP_HOST" >/dev/null

export MSSQL_LOCAL_STATE_DIR="$TEST_STATE/state"
export MSSQL_LOCAL_PORT_START=15433
export MSSQL_LOCAL_PORT_END=15533

"$SCRIPT" create "$TEST_ALIAS" "$BACKUP_HOST"
"$SCRIPT" status | grep -Fq "$TEST_ALIAS"
"$SCRIPT" stop "$TEST_ALIAS"
test "$(docker inspect -f '{{.State.Status}}' "mssql-local-$TEST_ALIAS")" = exited
"$SCRIPT" start "$TEST_ALIAS"
"$SCRIPT" import "$TEST_ALIAS" "$BACKUP_HOST"
docker exec "mssql-local-$TEST_ALIAS" /opt/mssql-tools18/bin/sqlcmd \
  -S localhost -U sa -P "$PASSWORD" -C -b -d "$TEST_ALIAS" -Q 'SELECT 1' >/dev/null
"$SCRIPT" destroy "$TEST_ALIAS"
test ! -e "$TEST_STATE/state/instances/$TEST_ALIAS.json"

printf 'PASS: Docker create/start/stop/import/destroy lifecycle\n'
