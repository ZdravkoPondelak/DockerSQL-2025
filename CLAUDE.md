# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

This repository contains Dockerfiles for building Microsoft SQL Server images on Ubuntu. There are two versions:

- `2022/Dockerfile` — SQL Server 2022 on Ubuntu 22.04 (jammy)
- `2025/Dockerfile` — SQL Server 2025 on Ubuntu 24.04 (noble)
- `dockerfile` (root) — Duplicate of the 2025 variant

## Docker Commands

**Build an image:**
```bash
# From the versioned directory
docker build -f 2025/Dockerfile -t mssql-2025 .
docker build -f 2022/Dockerfile -t mssql-2022 .
```

**Run a container:**
```bash
docker run -e MSSQL_SA_PASSWORD='<StrongPassword>' -p 1433:1433 mssql-2025
```

**Connect with sqlcmd (inside container):**
```bash
/opt/mssql-tools*/bin/sqlcmd -S localhost -U sa -P "${MSSQL_SA_PASSWORD}" -Q "SELECT @@VERSION"
```

## Architecture

Each Dockerfile follows the same single-layer RUN pattern to minimize image size:
1. Install prerequisites (curl, apt-transport-https, gnupg, ca-certificates)
2. Add Microsoft GPG key to `/usr/share/keyrings/microsoft.gpg`
3. Register the Microsoft apt repository for the target SQL Server version
4. Install `mssql-server` and `mssql-server-fts` (Full-Text Search)
5. Clean up apt cache

**Runtime requirements:**
- `MSSQL_SA_PASSWORD` must be set as an environment variable when starting the container (not baked into the image)
- `ACCEPT_EULA=Y` and `DEBIAN_FRONTEND=noninteractive` are set at build time
- Port 1433 is exposed; health check uses `sqlcmd SELECT 1` (30s interval, 30s start period)
- Architecture is locked to `amd64` via `FROM amd64/ubuntu:...`

## Key Difference Between Versions

| | 2022 | 2025 |
|---|---|---|
| Base image | `amd64/ubuntu:22.04` | `amd64/ubuntu:24.04` |
| Apt codename | `jammy` | `noble` |
| MS repo path | `ubuntu/22.04/mssql-server-2022` | `ubuntu/24.04/mssql-server-2025` |
