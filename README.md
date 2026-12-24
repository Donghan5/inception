# Inception

A WordPress site running on three Docker containers, each built from its own Dockerfile and connected with Docker Compose. 42 project.

Score: **100/100**

## Architecture

```mermaid
flowchart LR
    client([Browser]) -->|HTTPS 443| nginx[Nginx]
    nginx -->|FastCGI 9000| wordpress[WordPress and PHP-FPM]
    wordpress -->|3306| mariadb[(MariaDB)]
```

| Service | Role |
|---|---|
| `nginx` | Only public entry point. TLS 1.2 and 1.3 with a self-signed certificate |
| `wordpress` | WordPress 6.0 on PHP-FPM 7.3, installed and configured with WP-CLI |
| `mariadb` | Database, initialised on first start |

The images are based on `debian:buster`. The containers share a bridge network, and only port 443 is published.

## Setup

Requires Linux, `make`, `sudo` and the `docker-compose` command.

1. Create the environment file and replace every value:

   ```bash
   cp srcs/.env.example srcs/.env
   ```

2. Choose where data is stored. The default is `/home/donghank/data`; to change it, edit both `srcs/requirements/tools/data_path.txt` and the two `device` entries in `srcs/docker-compose.yml`.

3. Point the domain to your machine in `/etc/hosts`:

   ```
   127.0.0.1 donghank.42.fr
   ```

4. Start the stack, then open `https://donghank.42.fr`. The browser will warn about the self-signed certificate.

   ```bash
   make
   ```

The domain is also written in `nginx.conf`, in the certificate command of the Nginx Dockerfile and in the WordPress startup script. Change it in all of them to use another one.

| Command | Effect |
|---|---|
| `make` | Create the data directories, build the images and start the containers |
| `make stop` | Stop the containers |
| `make clean` | Remove the containers and volumes |
| `make fclean` | Also delete the data directories and **run `docker system prune -af`, which removes all unused images on the machine**, not only those of this project |
| `make re` | Run `clean`, then start again |

## Known issues

- Debian Buster has reached end of life, so its package repositories may be unavailable and the images may no longer build without changing the base image.
- `make config` fails because `config.sh` refers to `requirements/tool/` instead of `requirements/tools/`. Edit the paths by hand as described above.
- The WordPress volume is mounted on `/var/www/wordpress`, while WordPress is installed in `/var/www/html/wordpress`. Site files are therefore not stored in the volume or shared with Nginx.
