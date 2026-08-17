# Inception — Developer Documentation (`DEV_DOC.md`)

This document provides technical instructions for developers to set up, build, manage, and debug the **Inception** infrastructure codebase from scratch.

---

## 1. Setting Up the Environment from Scratch

### Prerequisites
On a Debian or Ubuntu system, install the required development tools and Docker runtime:

```bash
sudo apt update && sudo apt install -y docker.io docker-compose make openssl curl git rsync
sudo usermod -aG docker $USER
newgrp docker
```

### Configuration Files & Secrets Setup
Before launching the stack, ensure configuration files and secrets exist:

1. **Environment Variables File (`srcs/.env`):**
   ```env
   DOMAIN_NAME=odahriz.42.fr
   MYSQL_DATABASE=wordpress_db
   MYSQL_USER=wp_user
   WP_ADMIN_USER=superchief
   WP_ADMIN_EMAIL=superchief@42.fr
   WP_USER=editor42
   WP_USER_EMAIL=editor@42.fr
   ```

2. **Secrets Files (`secrets/` directory):**
   * `secrets/db_password.txt` → Database user password
   * `secrets/db_root_password.txt` → MariaDB root password
   * `secrets/credentials.txt` → WordPress Admin password (Line 1), Regular User password (Line 2)

---

## 2. Building & Launching the Project

Build and start the entire infrastructure using the root `Makefile`:

```bash
# Build custom images and run containers in detached mode
make

# Stop running containers
make down

# Remove containers, volumes, and built images
make clean

# Complete reset (cleans container images and wipes host persistent storage)
make fclean
```

---

## 3. Useful Commands for Container & Volume Management

### Container Operations
* **Inspect running containers:**
  ```bash
  docker-compose -f srcs/docker-compose.yml ps
  ```

* **Execute an interactive shell inside a container:**
  ```bash
  docker exec -it wordpress bash
  docker exec -it mariadb bash
  docker exec -it nginx bash
  ```

* **View live logs for debugging:**
  ```bash
  docker-compose -f srcs/docker-compose.yml logs -f [service_name]
  ```

### Volume & Network Operations
* **Inspect persistent volumes:**
  ```bash
  docker volume ls
  docker volume inspect srcs_mariadb_vol
  docker volume inspect srcs_wordpress_vol
  ```

* **Inspect custom bridge network:**
  ```bash
  docker network inspect srcs_inception
  ```

---

## 4. Persistent Storage Architecture

Data persistence is decoupled from container lifecycles using Docker named volumes mapped to host machine paths:

* **MariaDB Database Data:**
  * Host Path: `/home/odahriz/data/mariadb`
  * Container Mount: `/var/lib/mysql`
  * Volume Name: `mariadb_vol`

* **WordPress Website Files:**
  * Host Path: `/home/odahriz/data/wordpress`
  * Container Mount: `/var/www/wordpress`
  * Volume Name: `wordpress_vol`

Both volumes use local bind driver options (`driver_opts` with `type: none`, `o: bind`), ensuring all database entries and WordPress files persist on the host filesystem even if containers are destroyed with `make clean`.
