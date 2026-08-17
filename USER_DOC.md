# Inception — User Documentation (`USER_DOC.md`)

This guide explains how an end user or system administrator can operate and monitor the **Inception** infrastructure.

---

## 1. Services Provided by the Stack

The application infrastructure provides a secure, containerized WordPress publication platform consisting of three microservices:

| Service | Container Name | Description | Port Access |
|---|---|---|---|
| **NGINX** | `nginx` | HTTPS Web Server & TLS Proxy | Port `443` (Exposed to Host) |
| **WordPress** | `wordpress` | WordPress Application + PHP 8.2 FPM | Port `9000` (Internal Docker network only) |
| **MariaDB** | `mariadb` | Relational Database Engine | Port `3306` (Internal Docker network only) |

---

## 2. How to Start and Stop the Project

All service management commands are run from the project root directory using `make`:

* **Start all services:**
  ```bash
  make
  ```
  *(Creates required host data folders, builds Docker images, and launches all containers).*

* **Stop all services:**
  ```bash
  make down
  ```

* **Restart all services:**
  ```bash
  make re
  ```

---

## 3. Accessing the Website and Administration Panel

### Website Access
Open your web browser and navigate to:
```text
https://odahriz.42.fr
```
*(Or `https://localhost:8443` if using port forwarding).*

> **Note on Security Warning:** Because NGINX uses a self-signed TLS certificate, your web browser will display a privacy warning. Click **Advanced** and select **Proceed to site**.

### WordPress Admin Panel Access
Access the WordPress administration dashboard at:
```text
https://odahriz.42.fr/wp-login.php
```

---

## 4. Credentials Management

Credentials and passwords are strictly separated from source code and managed via **Docker Secrets** located inside the `secrets/` directory on the host:

* **WordPress Admin Username:** `superchief`
* **WordPress Admin Password:** Stored in `secrets/credentials.txt` (Line 1)
* **WordPress Regular User:** `editor42`
* **WordPress Regular Password:** Stored in `secrets/credentials.txt` (Line 2)
* **MariaDB User Password:** Stored in `secrets/db_password.txt`
* **MariaDB Root Password:** Stored in `secrets/db_root_password.txt`

---

## 5. Checking Service Health & Status

You can verify that all containers are running properly using the following commands:

* **View running containers:**
  ```bash
  docker ps
  ```
  *Expected status:* All 3 containers (`mariadb`, `wordpress`, `nginx`) should show status `Up`.

* **Check container logs:**
  ```bash
  docker logs nginx
  docker logs wordpress
  docker logs mariadb
  ```

* **Verify HTTPS TLS connection:**
  ```bash
  curl -k -v https://odahriz.42.fr 2>&1 | grep TLS
  ```
