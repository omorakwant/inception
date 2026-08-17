FROM debian:bookworm

# Install MariaDB and cleanup apt cache to minimize image size
RUN apt-get update && \
    apt-get install -y mariadb-server && \
    rm -rf /var/lib/apt/lists/*

# Copy configuration and initialization entrypoint script
COPY conf/50-server.cnf /etc/mysql/mariadb.conf.d/50-server.cnf
COPY tools/init-db.sh /usr/local/bin/init-db.sh
RUN chmod +x /usr/local/bin/init-db.sh

EXPOSE 3306

#exec from ENTRYPOINT ensures init-db.sh runs as PID 1
ENTRYPOINT ["init-db.sh"]
