*This project has been created as part of the 42 curriculum by odahriz.*

# Inception

## Description
**Inception** is a System Administration and DevOps project at 42 school. The objective is to design, build, and deploy a small infrastructure of containerized services using **Docker** and **Docker Compose** inside a dedicated Virtual Machine. 

The stack consists of three isolated services running on Debian Bookworm:
* **NGINX:** Serves as the sole HTTPS entrypoint on port `443` enforcing `TLSv1.2` / `TLSv1.3`.
* **WordPress + PHP-FPM:** Web application processing PHP requests on TCP port `9000`.
* **MariaDB:** Database engine storing WordPress data on TCP port `3306`.

All containers communicate over a custom Docker bridge network (`inception`) and persist data in host-backed named volumes at `/home/odahriz/data/`.

---

## Instructions

### Prerequisites
* Docker Engine (`docker.io`)
* Docker Compose (`docker-compose`)
* `make` utility

### Execution & Management
Run all commands from the repository root:

* **Start the Infrastructure:**
  ```bash
  make
  ```
  *(Creates data directories, builds custom Docker images, and starts containers in background mode).*

* **Stop the Infrastructure:**
  ```bash
  make down
  ```

* **Clean Containers & Images:**
  ```bash
  make clean
  ```

* **Full Reset (Clean containers, images & purge persistent database files):**
  ```bash
  make fclean
  ```

* **Rebuild Everything from Scratch:**
  ```bash
  make re
  ```

---

## Technical Comparisons & Design Choices

### Virtual Machines vs Docker Containers
* **Virtual Machines (VMs):** Virtualize complete hardware resources (CPU, RAM, Disk) and run an entire guest operating system with its own kernel on top of a hypervisor. This results in heavy resource consumption, slower boot times, and higher overhead.
* **Docker Containers:** Utilize OS-level virtualization. Containers share the host operating system kernel while isolating processes, filesystems, and networking using Linux `namespaces` and `cgroups`. They boot instantly, consume minimal memory (~20MB per container vs ~2GB per VM), and deliver native performance.

### Secrets vs Environment Variables
* **Environment Variables:** Injected into process environments. They are convenient for non-sensitive configurations (like domain names or database names). However, they can be inspected via `docker inspect` or read in `/proc/1/environ`, making them insecure for sensitive credentials.
* **Docker Secrets:** Securely mount sensitive data (passwords, private keys) directly into the container's memory (`tmpfs` at `/run/secrets/`). Passwords are never baked into container images or visible via `docker inspect`, preventing accidental leaks.

### Docker Network vs Host Network
* **Host Network (`--net=host`):** Removes network isolation between the container and host. The container shares the host's IP and ports directly, bypassing container firewalls.
* **Docker Bridge Network (`docker-network`):** Creates an isolated virtual software bridge interface. Containers can communicate with each other using container names as DNS hostnames (e.g. `mariadb:3306`), while preventing unexposed internal ports (like 3306 or 9000) from being accessed externally.

### Docker Volumes vs Bind Mounts
* **Bind Mounts:** Directly map any host file or directory path into a container. They depend heavily on host file structures and host permission setups.
* **Docker Named Volumes:** Managed entirely by Docker daemon (`/var/lib/docker/volumes/`). In our configuration, we use named volumes backed by local storage (`type: none`, `o: bind`, `device: /home/odahriz/data/...`), satisfying subject rules for named volumes while maintaining explicit persistent host storage paths.

---

## Resources & AI Usage

### References & Documentation
* [Docker Official Documentation](https://docs.docker.com/)
* [Docker Compose Specification](https://docs.docker.com/compose/)
* [NGINX Administration Guide](https://nginx.org/en/docs/)
* [WP-CLI Command Reference](https://developer.wordpress.org/cli/commands/)
* [MariaDB Knowledge Base](https://mariadb.com/kb/en/)

### AI Assistance Statement
AI assistance was utilized during this project for:
* **Architecture Planning:**workflow diagrams, and subject compliance checklists.
* **Troubleshooting & Debugging:** Identifying build failures (e.g., WP-CLI release download rate limits and Docker Compose service build paths).
* **Documentation:** Structuring clear Markdown guides (`README.md`, `USER_DOC.md`, `DEV_DOC.md`).
