FROM debian:bookworm

# Install NGINX and OpenSSL
RUN apt-get update && \
    apt-get install -y nginx openssl && \
    rm -rf /var/lib/apt/lists/*

# Copy NGINX configuration and SSL setup script
COPY conf/nginx.conf /etc/nginx/nginx.conf
COPY tools/setup-ssl.sh /usr/local/bin/setup-ssl.sh
RUN chmod +x /usr/local/bin/setup-ssl.sh

EXPOSE 443

# Exec form ENTRYPOINT ensures setup-ssl.sh runs as PID 1
ENTRYPOINT [ "setup-ssl.sh" ]