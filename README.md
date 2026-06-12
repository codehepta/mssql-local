# mssql-local

`mssql-local` runs multiple isolated SQL Server backup files as local Docker
instances. Each alias gets its own container, persistent volume, database, and
automatically assigned localhost port.

## Features

- Restore native SQL Server `.bak` files with one command
- Run multiple dumps concurrently under memorable aliases
- Bind SQL Server ports only to `127.0.0.1`
- Preserve volumes across stop/start
- Replace only the selected alias when importing a newer dump
- Show every managed instance and its source dump

## Requirements

- Bash 4+
- Docker
- `jq`
- Python 3

The default image is `mcr.microsoft.com/mssql/server:2022-latest`. On Apple
Silicon it runs through Docker's `linux/amd64` emulation.

## Install

```bash
git clone https://github.com/codehepta/mssql-local.git
cd mssql-local
./install.sh
```

Ensure `~/.local/bin` is in your `PATH`:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

## Usage

```bash
mssql-local create prod-june ./production.bak
mssql-local create test-data ./test.bak

mssql-local status
mssql-local status prod-june

mssql-local stop prod-june
mssql-local start prod-june

# Deletes only prod-june's existing volume, then restores the new dump.
mssql-local import prod-june ./new-production.bak

mssql-local destroy test-data
mssql-local help
```

New instances use the alias as their restored database name. Ports are selected
automatically from `14333-14499`.

## Connection

Run `mssql-local status <alias>` to see the connection details:

```text
Server:   127.0.0.1,<assigned-port>
Database: <alias>
Username: sa
Password: LocalMssql!2026
```

Change the password constant near the top of `bin/mssql-local` before creating
instances. All aliases managed by one installed script use that password.
Existing containers retain the password they were created with until imported.

## Configuration

| Environment variable | Default |
|---|---|
| `MSSQL_LOCAL_STATE_DIR` | `~/.local/share/mssql-local` |
| `MSSQL_LOCAL_IMAGE` | `mcr.microsoft.com/mssql/server:2022-latest` |
| `MSSQL_LOCAL_PLATFORM` | `linux/amd64` |
| `MSSQL_LOCAL_PORT_START` | `14333` |
| `MSSQL_LOCAL_PORT_END` | `14499` |
## Data Safety

- `stop` preserves the selected alias's volume.
- `create` refuses to overwrite an existing alias.
- `import` permanently deletes only the selected alias's existing volume.
- `destroy` permanently deletes only the selected alias's container and volume.
- Dump paths are recorded as metadata, but dump files are never copied into the
  project or deleted.

## Development

```bash
make test
make integration
make lint
```

The integration test creates temporary SQL Server containers and cleans them up
afterwards.

## License

MIT
