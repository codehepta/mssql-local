# Security Policy

## Reporting

Please report vulnerabilities privately through GitHub Security Advisories.
Do not open a public issue for an unpatched vulnerability.

## Local Security Model

`mssql-local` is intended for local development only. SQL Server ports bind to
`127.0.0.1`, but restored dumps may still contain sensitive production data.

- Set a strong `SA_PASSWORD` constant in your installed script.
- Keep dump files and `~/.local/share/mssql-local` private.
- Destroy instances when they are no longer needed.
- Do not use this tool to expose SQL Server to untrusted networks.
