FROM debian:bookworm

# Install PHP-FPM, PHP MySQL extension, WP-CLI dependencies & client
RUN apt-get update && \
    apt-get install -y \
        php-fpm \
        php-mysql \
        php-curl \
        php-gd \
        php-xml \
        php-mbstring \
        curl \
        mariadb-client && \
    rm -rf /var/lib/apt/lists/*

# Install WP-CLI (WordPress Command Line Interface tool)
RUN curl -sSL https://github.com/wp-cli/wp-cli/releases/download/v2.10.0/wp-cli-2.10.0.phar -o /usr/local/bin/wp && \
    chmod +x /usr/local/bin/wp
    
# Create target web root directory
RUN mkdir -p /var/www/wordpress

# Copy pool configuration & setup entrypoint script
COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/setup-wp.sh /usr/local/bin/setup-wp.sh
RUN chmod +x /usr/local/bin/setup-wp.sh

WORKDIR /var/www/wordpress

EXPOSE 9000

# Exec form ENTRYPOINT ensures setup-wp.sh runs as PID 1
ENTRYPOINT ["setup-wp.sh"]