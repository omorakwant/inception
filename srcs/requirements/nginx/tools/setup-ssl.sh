#!/bin/bash
set -e

# Generate self-signed SSL/TLS certificate if not present
if [ ! -f /etc/ssl/certs/nginx.crt ]; then
    echo "⚡ Generating self-signed TLS certificate for ${DOMAIN_NAME}..."
    mkdir -p /etc/ssl/private /etc/ssl/certs
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/ssl/private/nginx.key \
        -out /etc/ssl/certs/nginx.crt \
        -subj "/C=MA/ST=State/L=City/O=42/CN=${DOMAIN_NAME}"
    echo "✅ TLS Certificate generated!"
fi

# CRITICAL PID 1 RULE: Run NGINX in foreground (daemon off;) as PID 1
echo "🚀 Starting NGINX..."
exec nginx -g "daemon off;"
