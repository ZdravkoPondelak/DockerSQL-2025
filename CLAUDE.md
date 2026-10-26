# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This repository contains a single `Dockerfile` (repo root) that builds Microsoft SQL Server 2025 with Full-Text Search on Ubuntu 24.04 (noble).

## Docker Commands

**Build an image:**
```bash
docker build -t mssql-2025 .
```

**Run a container (with persistent data volume):**
```bash
docker run -d --name mssql2025 -e MSSQL_SA_PASSWORD='<StrongPassword>' \
  -p 1433:1433 -v mssql2025-data:/var/opt/mssql mssql-2025
```

**Connect with sqlcmd (inside container):**
```bash
docker exec -it mssql2025 sqlcmd -S localhost -U sa -P '<StrongPassword>' -C -Q "SELECT @@VERSION"
```
`-C` (trust server certificate) is required: mssql-tools18 encrypts by default and the server uses a self-signed cert.

## Architecture

The Dockerfile uses a single RUN layer to minimize image size:
1. Install prerequisites (curl, ca-certificates, gnupg)
2. Add Microsoft GPG key to `/usr/share/keyrings/microsoft.gpg`
3. Register two Microsoft apt repos: `ubuntu/24.04/mssql-server-2025` and `ubuntu/24.04/prod` (for tools)
4. Install `mssql-server`, `mssql-server-fts` (Full-Text Search), `mssql-tools18` (sqlcmd) and `unixodbc`
5. Make `/var/opt/mssql` owned by the `mssql` user
6. Purge gnupg and clean the apt cache

**Runtime details:**
- `MSSQL_SA_PASSWORD` must be set when starting the container (not baked into the image)
- `ACCEPT_EULA=Y` and `MSSQL_PID=Developer` are set as ENV; `DEBIAN_FRONTEND` is a build-time ARG only
- `/opt/mssql/bin` and `/opt/mssql-tools18/bin` are on `PATH`
- Runs as non-root user `mssql`; default command is `CMD ["/opt/mssql/bin/sqlservr"]`
- Port 1433 is exposed; health check runs `sqlcmd -C ... SELECT 1` (30s interval, 60s start period, 5 retries)
- Architecture is locked to `amd64` via `FROM amd64/ubuntu:24.04`
