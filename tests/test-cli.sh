#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
SCRIPT="$ROOT/bin/mssql-local"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

bash -n "$SCRIPT"
bash -n "$ROOT/install.sh"
bash -n "$ROOT/tests/test-integration.sh"

help_output="$("$SCRIPT" help)"
grep -Fq 'mssql-local create <alias> <dump-file>' <<<"$help_output" ||
  fail "help must document create"
grep -Fq 'mssql-local import <alias> <dump-file>' <<<"$help_output" ||
  fail "help must document import"
grep -Fq 'mssql-local status [alias]' <<<"$help_output" ||
  fail "help must document status"
grep -Fq 'Connections bind only to 127.0.0.1' <<<"$help_output" ||
  fail "help must document localhost-only binding"

printf 'PASS: CLI contract and shell syntax\n'
