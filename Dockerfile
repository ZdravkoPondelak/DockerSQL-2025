# SQL Server 2025 on Ubuntu 24.04
# Based on: https://github.com/Microsoft/mssql-docker

FROM amd64/ubuntu:24.04

# Environment variables (SA_PASSWORD must be set at runtime)
ENV ACCEPT_EULA=Y \
    DEBIAN_FRONTEND=noninteractive

# Install prerequisites, add Microsoft repo, install SQL Server, and cleanup in one layer
RUN apt-get update && \
    apt-get install -yq --no-install-recommends \
        curl \
        apt-transport-https \
        gnupg \
        ca-certificates && \
    # Add Microsoft GPG key (modern approach, apt-key is deprecated)
    curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | \
        gpg --dearmor -o /usr/share/keyrings/microsoft.gpg && \
    # Add Microsoft SQL Server repository
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/ubuntu/24.04/mssql-server-2025 noble main" > \
        /etc/apt/sources.list.d/mssql-server.list && \
    # Install SQL Server and Full-Text Search
    apt-get update && \
    apt-get install -y --no-install-recommends \
        mssql-server \
        mssql-server-fts && \
    # Cleanup to reduce image size
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Document the default SQL Server port
EXPOSE 1433

# Health check to verify SQL Server is responding
HEALTHCHECK --interval=30s --timeout=10s --start-period=30s --retries=3 \
    CMD /opt/mssql-tools*/bin/sqlcmd -S localhost -U sa -P "${MSSQL_SA_PASSWORD}" -Q "SELECT 1" || exit 1

# Run SQL Server process
ENTRYPOINT ["/opt/mssql/bin/sqlservr"]