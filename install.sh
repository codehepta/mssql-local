#!/usr/bin/env bash
set -Eeuo pipefail

TARGET_DIR="${MSSQL_LOCAL_INSTALL_DIR:-$HOME/.local/bin}"
SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

mkdir -p "$TARGET_DIR"
install -m 0755 "$SOURCE_DIR/bin/mssql-local" "$TARGET_DIR/mssql-local"

printf 'Installed mssql-local to %s/mssql-local\n' "$TARGET_DIR"
case ":$PATH:" in
  *":$TARGET_DIR:"*) ;;
  *)
    printf 'Add this line to your shell profile:\n'
    printf '  export PATH="%s:%s"\n' "$TARGET_DIR" "\$PATH"
    ;;
esac
