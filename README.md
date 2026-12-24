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
| `wordpress` | WordPress 7.2 on PHP-FPM 8.2, installed and configured with WP-CLI |
| `mariadb` | Database, initialised on first start |

The images are based on `debian:bookworm`. The containers share a bridge network, and only port 443 is published.
The site files are in a volume that WordPress writes and Nginx reads; the database has its own volume. Both are
directories on the host, so they survive `make clean`.

```
srcs/
├── docker-compose.yml        services, volumes and network
├── .env.example              all settings
└── requirements/
    ├── nginx/                Dockerfile, conf/nginx.conf
    ├── wordpress/            Dockerfile, conf/, tools/start.sh (installs the site on the first start)
    └── mariadb/              Dockerfile, conf/, tools/start.sh (creates the database on the first start)
```

## Setup

Requires Linux, `make` and Docker with the Compose plugin (`docker compose`). Your user needs access to Docker.

1. Create the environment file and replace the values. The domain and the data directory are only set here.

   ```bash
   cp srcs/.env.example srcs/.env
   ```

2. Point the domain to your machine in `/etc/hosts`, for example:

   ```
   127.0.0.1 login.42.fr
   ```

3. Start the stack, then open `https://login.42.fr`. The browser will warn about the self-signed certificate.

   ```bash
   make
   ```

| Command | Effect |
|---|---|
| `make` | Create the data directories, build the images and start the containers |
| `make stop` | Stop the containers |
| `make clean` | Remove the containers; the site and the database are kept |
| `make fclean` | Also remove the images of this project and delete all data (asks for `sudo`) |
| `make re` | Run `clean`, then start again |

The accounts and passwords in `.env` are only used on the first start. To change them there afterwards, run
`make fclean` first.
