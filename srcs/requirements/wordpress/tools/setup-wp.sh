#!/bin/bash
set -e 

# Read passwords from mounted Docker Secrets
DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(sed -n '1p' /run/secrets/credentials)
WP_USER_PASSWORD=$(sed -n '2p' /run/secrets/credentials)
cd /var/www/wordpress
# 1. Wait for MariaDB container to be ready on port 3306
echo "⏳ Waiting for MariaDB at mariadb:3306..."
while ! mariadb -h mariadb -u "${MYSQL_USER}" -p"${DB_PASSWORD}" "${MYSQL_DATABASE}" -e "SELECT 1;" &>/dev/null; do
    sleep 2
done
echo "✅ Connected to MariaDB!"
# 2. Download and configure WordPress core files if not already present
if [ ! -f "wp-config.php" ]; then
    echo "⚡ Downloading WordPress core via WP-CLI..."
    wp core download --allow-root
    echo "⚡ Generating wp-config.php..."
    wp config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --allow-root
    echo "⚡ Installing WordPress site & admin account..."
    wp core install \
        --url="https://${DOMAIN_NAME}" \
        --title="Inception - ${DOMAIN_NAME}" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --skip-email \
        --allow-root
    echo "⚡ Creating regular second user..."
    wp user create \
        "${WP_USER}" \
        "${WP_USER_EMAIL}" \
        --user_pass="${WP_USER_PASSWORD}" \
        --role=author \
        --allow-root
    echo "✅ WordPress setup completed successfully!"
fi
# Ensure runtime socket directory exists
mkdir -p /run/php
# CRITICAL PID 1 RULE: Run php-fpm in foreground (-F) as PID 1
echo "🚀 Starting PHP-FPM..."
exec php-fpm8.2 -F