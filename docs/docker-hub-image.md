# Postgresto

A single-container deployment with PostgreSQL, Liquibase migrations, PostgREST, Swagger UI, and nginx. Supports linux/amd64 and linux/arm64.

## Quick start

```bash
docker run -d --name postgresto -p 7777:7777  voronczoff/postgresto:latest
```

Open http://localhost:7777/postgresto in browser.

## Environment variables

For `docker run`, pass overrides with `-e NAME=value`.

| Variable | Default | Purpose |
| --- | --- | --- |
| `PGUSER` | `postgres` | PostgreSQL user |
| `PGPASSWORD` | `postgres` | PostgreSQL password |
| `PGDATABASE` | `postgresto-local` | Database name |
| `PGPORT` | `5432` | PostgreSQL port inside the container |
| `PGSCHEMAS` | `postgresto,docs,public` | Schemas exposed by PostgREST |
| `CONTEXTS` | empty | Optional Liquibase contexts |
| `PGRST_DB_ANON_ROLE` | `postgres` | PostgreSQL role used for anonymous API requests |
| `PGRST_JWT_SECRET` | empty | Secret used by PostgREST to validate JWTs |
| `PGRST_JWT_ROLE_CLAIM_KEY` | `$.role` | JWT claim containing the database role |
| `PGRST_OPENAPI_SERVER_PROXY_URI` | `http://localhost:7777/postgresto/api` | Public API URL used by Swagger Try it out |
| `VITE_BASE_PATH` | `/postgresto` | Base path for the UI and API |
| `VITE_OIDC_AUTHORITY` | empty | OpenID Connect authority URL |
| `VITE_OIDC_CLIENT_ID` | empty | OpenID Connect client ID |

If you change the external hostname, port, or path, set `PGRST_OPENAPI_SERVER_PROXY_URI` to the public API URL. Set both OIDC values to configure OpenID Connect.

## Database volume

Compose mounts `./volumes/db` on the host at `/var/lib/postgresql` in the container. This preserves database files when the container is recreated. The host directory is relative to the directory where you run the command.

To run without a host bind mount, omit `-v ./volumes/db:/var/lib/postgresql`. The image declares this path as a Docker volume, so Docker uses an anonymous volume.

```bash
docker run -d \
  --name postgresto \
  -p 7777:7777 \
  -p 54321:5432 \
  -v ./volumes/db:/var/lib/postgresql \
  voronczoff/postgresto:latest
```

## Docker Compose example

```yaml
name: ${AppName:-postgresto}

services:
  postgresto:
    image: voronczoff/postgresto:latest
    container_name: ${AppName:-postgresto}
    environment:
      PGUSER: ${PGUSER:-postgres}
      PGPASSWORD: ${PGPASSWORD:-postgres}
      PGDATABASE: ${PGDATABASE:-postgresto-local}
      PGPORT: ${PGPORT:-5432}
      PGSCHEMAS: ${PGSCHEMAS:-postgresto,docs,public}
      CONTEXTS: ${CONTEXTS:-}
      PGRST_DB_ANON_ROLE: ${PGRST_DB_ANON_ROLE:-postgres}
      PGRST_JWT_SECRET: ${PGRST_JWT_SECRET:-}
      PGRST_JWT_ROLE_CLAIM_KEY: ${PGRST_JWT_ROLE_CLAIM_KEY:-$$.role}
      PGRST_OPENAPI_SERVER_PROXY_URI: ${PGRST_OPENAPI_SERVER_PROXY_URI:-http://localhost:8888${VITE_BASE_PATH:-/postgresto}/api}
      VITE_BASE_PATH: ${VITE_BASE_PATH:-/postgresto}
      VITE_OIDC_AUTHORITY: ${VITE_OIDC_AUTHORITY:-}
      VITE_OIDC_CLIENT_ID: ${VITE_OIDC_CLIENT_ID:-}
    ports:
      - "12345:5432"
      - "8888:7777"
    volumes:
      - ./volumes/db:/var/lib/postgresql
    restart: unless-stopped
```

GitHub: [github.com/voronczoff/postgresto](https://github.com/voronczoff/postgresto)
