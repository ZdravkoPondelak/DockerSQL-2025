# SQL Server 2025 + Full-Text Search on Ubuntu 24.04
# Based on: https://github.com/Microsoft/mssql-docker

FROM amd64/ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive

# MSSQL_SA_PASSWORD must be supplied at runtime
ENV ACCEPT_EULA=Y \
    MSSQL_PID=Developer \
    PATH="/opt/mssql/bin:/opt/mssql-tools18/bin:${PATH}"

RUN apt-get update && \
    apt-get install -y --no-install-recommends curl ca-certificates gnupg && \
    # Microsoft signing key
    curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | \
        gpg --dearmor -o /usr/share/keyrings/microsoft.gpg && \
    # SQL Server 2025 repo + prod repo (for mssql-tools18 / sqlcmd)
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/ubuntu/24.04/mssql-server-2025 noble main" \
        > /etc/apt/sources.list.d/mssql-server-2025.list && \
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/ubuntu/24.04/prod noble main" \
        > /etc/apt/sources.list.d/microsoft-prod.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
        mssql-server \
        mssql-server-fts \
        mssql-tools18 \
        unixodbc && \
    # Run as non-root
    mkdir -p /var/opt/mssql && \
    chown -R mssql:mssql /var/opt/mssql && \
    # Cleanup
    apt-get purge -y --auto-remove gnupg && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

USER mssql

EXPOSE 1433

HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=5 \
    CMD /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "${MSSQL_SA_PASSWORD}" -C -b -Q "SELECT 1" -o /dev/null || exit 1

CMD ["/opt/mssql/bin/sqlservr"]
