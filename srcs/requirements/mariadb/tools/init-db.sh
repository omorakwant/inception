#!/bin/bash
set -e

# Read sensitive passwords from mounted Docker Secrets files
DB_PASSWORD=$(cat /run/secrets/db_password)
DB_ROOT_PASSWORD=$(cat /run/secrets/db_root_password)

# Ensure runtime directory exists with proper permissions
mkdir -p /run/mysqld
chown -R mysql:mysql /run/mysqld /var/lib/mysql

# Only run initialization if database folder doesn't already exist (handles volume restarts)
if [ ! -d "/var/lib/mysql/${MYSQL_DATABASE}" ]; then
    echo "⚡ Initializing MariaDB database..."

    # mysqld --bootstrap executes SQL statements directly without opening network sockets
    mysqld --user=mysql --bootstrap << EOF
USE mysql;
FLUSH PRIVILEGES;

-- Set root password
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';

-- Create WordPress database
CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` CHARACTER SET utf8 COLLATE utf8_general_ci;

-- Create WordPress user allowed to connect from ANY container inside the docker network ('%')
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON \`${MYSQL_DATABASE}\`.* TO '${MYSQL_USER}'@'%';

FLUSH PRIVILEGES;
EOF

    echo "✅ MariaDB initialization completed successfully!"
fi

# CRITICAL PID 1 RULE: Replaces bash process with mysqld as PID 1
exec mysqld --user=mysql
