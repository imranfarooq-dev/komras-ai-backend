# Deployment

Container image, local orchestration and the CI/CD pipeline for the Komras AI backend
(Node + Express + TypeScript + Prisma / PostgreSQL).

## Architecture

```
                 docker-compose (network: backend)
   ┌──────────────────────────────────────────────────────┐
   │                                                        │
   │   api  (ghcr.io/imranfarooq-dev/komras-ai-backend)     │
   │   - Express on port 8000 (published to the host)       │
   │   - GET /health -> {"status":"ok"}                     │
   │           │  DATABASE_URL -> postgres:5432             │
   │           ▼                                            │
   │   postgres  (postgres:16-alpine)                       │
   │   - internal only, NO published port                   │
   │   - reachable from api by the service name `postgres`  │
   │                                                        │
   └──────────────────────────────────────────────────────┘
```

- **Image:** `ghcr.io/imranfarooq-dev/komras-ai-backend`, tagged `latest` and the commit SHA.
- **Service:** `api`, listens on port **8000** (the app reads `PORT`; the image defaults it to 8000).
- **Dependency:** `postgres` on port 5432, internal to the `backend` network only.
- **Volumes:** `pgdata` (database) and `uploads` (`/app/src/uploads`, runtime file uploads).

## Network and internal communication

Both services join the user-defined bridge network `backend`. The `api` container reaches the
database at `postgres:5432` via Docker's internal DNS (the `postgres` service name) — never over
the host. PostgreSQL publishes **no** host port, so it is unreachable from outside the compose
network. Only `api` is published, on `8000:8000`.

`depends_on` with `condition: service_healthy` holds `api` until PostgreSQL passes its
`pg_isready` healthcheck. The `api` container has its own healthcheck that polls `/health`.

## Image build

Multi-stage `Dockerfile` on `node:20-alpine`:

1. **builder** — `npm ci`, `npx prisma generate --schema=./src/prisma/schema.prisma`, `npm run build`.
2. **runtime** — slim, non-root (`node` user), production dependencies only, the generated Prisma
   client copied from the builder, `tini` as PID 1, `EXPOSE 8000`, and a `HEALTHCHECK` on `/health`.

`prisma generate` needs no database, so the image builds anywhere.

## Configuration

Copy `.env.example` to `.env` and fill in the values. Compose reads `.env` automatically.

| Variable | Purpose |
| --- | --- |
| `PORT` | Host port for `api` (container listens on 8000) |
| `POSTGRES_USER` / `POSTGRES_PASSWORD` / `POSTGRES_DB` | PostgreSQL credentials |
| `DATABASE_URL` | Prisma connection string (points at `postgres` by service name) |
| `JWT_SECRET` | Auth token signing secret |
| `CLOUDINARY_CLOUD_NAME` / `CLOUDINARY_API_KEY` / `CLOUDINARY_API_SECRET` | Media uploads |

## Local usage

```bash
make config        # validate the compose file
make up            # build + start api and postgres
make health        # curl the /health endpoint
make logs          # follow the api logs
make down          # stop
make clean         # stop and remove volumes
```

Or directly:

```bash
docker compose up -d --build
curl http://127.0.0.1:8000/health
```

## CI/CD

- **`.github/workflows/ci.yml`** — type check and build on every push/PR (unchanged).
- **`.github/workflows/docker-publish.yml`** — on `v*` tags and manual dispatch: builds on GitHub's
  hosted runner and pushes `:latest` and `:<sha>` to GHCR using the automatic `GITHUB_TOKEN` (no extra
  secrets), with GitHub Actions layer caching. It is intentionally not triggered on every push to
  `main`, so routine pushes never run a container build.
- **`.github/workflows/deploy.yml`** — runs on push to `main` and manual dispatch, on a
  **self-hosted** runner (the user's Mac). It logs in to GHCR, then runs
  `docker compose pull && docker compose up -d && docker image prune -f`. Jobs are serialized per
  ref via `concurrency` with `cancel-in-progress`, so a newer push supersedes an in-flight deploy.

### Required GitHub secrets

None beyond the built-in `GITHUB_TOKEN`. Both `docker-publish.yml` (`packages: write`) and
`deploy.yml` (`packages: read`) authenticate to GHCR with `GITHUB_TOKEN`.

## Runner and host prerequisites

Deploy runs on a self-hosted macOS runner — see `RUNNER-SETUP.md` for registration. On that Mac:
keep Docker Desktop running and keep a populated `.env` (from `.env.example`) beside
`docker-compose.yml`. Until a runner is registered, deploy jobs queue rather than fail. Each deploy
pulls the newest `:latest` image and recreates the `api` container.
