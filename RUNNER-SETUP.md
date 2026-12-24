# Self-hosted runner setup (macOS)

The `Deploy` workflow (`.github/workflows/deploy.yml`) runs on a **self-hosted** runner on your
Mac. On every push to `main` (or a manual run) it logs in to GHCR, pulls the newest image and
runs `docker compose up -d`. Until a runner is registered, deploy jobs simply queue (and are
cancelled by the next push via `concurrency`), so they never fail the pipeline.

## Prerequisites

- **Docker Desktop running** on the Mac (the runner shells out to `docker compose`).
- A checkout location holding `docker-compose.yml` and a populated `.env` (the runner uses the
  repository checkout it creates; keep a real `.env` beside it, see `.env.example`).

## Register the runner

1. In GitHub: **Repository → Settings → Actions → Runners → New self-hosted runner**, platform
   **macOS**. GitHub shows a download snippet and a registration **token** (the token is yours to
   generate; it expires quickly).
2. Download and unpack the runner, then configure it against this repository:

   ```bash
   ./config.sh \
     --url https://github.com/imranfarooq-dev/komras-ai-backend \
     --token <THEIR_TOKEN> \
     --labels self-hosted
   ```

3. Run it, either in the foreground:

   ```bash
   ./run.sh
   ```

   or as a background service that survives reboots:

   ```bash
   ./svc.sh install
   ./svc.sh start
   ```

## Verify

- The runner appears green under **Settings → Actions → Runners**.
- Push to `main` (or run **Actions → Deploy → Run workflow**); the job lands on the runner,
  pulls `ghcr.io/imranfarooq-dev/komras-ai-backend:latest` and recreates the `api` container.

## Notes

- The workflow authenticates to GHCR with the built-in `GITHUB_TOKEN` (`packages: read`); no extra
  secrets are required.
- Keep Docker Desktop running before a deploy; a stopped Docker daemon is the usual cause of a
  failed `docker compose pull`.
- Deploy jobs are serialized per ref (`concurrency: deploy-<ref>`, `cancel-in-progress`), so a newer
  push supersedes an in-flight deploy instead of stacking.
