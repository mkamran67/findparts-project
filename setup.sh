#!/usr/bin/env bash
# Sets up a new Ubuntu machine for FindParts and starts the backend.
#
# Idempotent: re-running it installs what is missing and brings the stack back up.
# The frontend is not started here; `npm run dev` in findparts-frontend does that.
set -euo pipefail
cd "$(dirname "$0")"

log() { printf '\n==> %s\n' "$1"; }

# Docker needs sudo before the user is in its group; later calls reuse whichever works.
DOCKER=docker
if ! docker info >/dev/null 2>&1; then
    DOCKER="sudo docker"
fi

if command -v apt-get >/dev/null 2>&1; then
    log "system packages"
    sudo apt-get update -qq
    sudo apt-get install -y -qq git make curl ca-certificates gnupg

    log "docker (engine and compose plugin)"
    if ! command -v docker >/dev/null 2>&1; then
        curl -fsSL https://get.docker.com | sh
        sudo usermod -aG docker "$USER" || true
    fi

    log "node 24.15 or later (the frontend's engines floor)"
    if ! command -v node >/dev/null 2>&1 ||
        [ "$(printf '%s\n' v24.15.0 "$(node -v)" | sort -V | head -n 1)" != v24.15.0 ]; then
        curl -fsSL https://deb.nodesource.com/setup_24.x | sudo -E bash -
        sudo apt-get install -y -qq nodejs
    fi
else
    log "not Ubuntu: assuming the tools are already installed"
fi

log "uv (python 3.13 and the backend's dependencies)"
if ! command -v uv >/dev/null 2>&1; then
    curl -LsSf https://astral.sh/uv/install.sh | sh
fi
export PATH="$HOME/.local/bin:$PATH"

log "backend dependencies"
cd findparts-backend
uv sync --frozen --extra browser  # the browser fetcher crawls CARiD and PartsGeek

# The seed commands below run on the host and read it. Never overwrite one that exists.
[ -f .env ] || cp .env.example .env

log "starting the backend: database, mail, migrations, api and worker"
$DOCKER compose --profile app up -d --build db mail migrate api worker

log "waiting for the database to accept connections"
for _ in $(seq 1 60); do
    if $DOCKER compose exec -T db pg_isready -U findparts >/dev/null 2>&1; then
        break
    fi
    sleep 1
done
$DOCKER compose exec -T db pg_isready -U findparts

log "seeding reference data (idempotent; the demo stores crawl their recorded pages offline)"
# Seeded from the host, not the container: the demo crawl reads the recorded
# pages under tests/fixtures, which the api image does not carry.
uv run findparts seed categories
# The vehicle tree is one NHTSA pass per make and year; only fetch it once.
if [ "$($DOCKER compose exec -T db psql -U findparts -d findparts -tAc 'SELECT count(*) FROM vehicle')" = "0" ]; then
    uv run findparts seed vehicles
fi
# Checked on its own, so a run that stopped between the two still gets them.
if [ "$($DOCKER compose exec -T db psql -U findparts -d findparts -tAc 'SELECT count(engine) FROM vehicle')" = "0" ]; then
    uv run findparts seed engines
fi
# The demo pages are served on this machine, so only the scraper beside them can read them.
FINDPARTS_SCRAPER_URL=http://localhost:8010 uv run findparts seed demo

log "done"
echo "  api      http://localhost:8000  (readiness: /ready)"
echo "  scraper  http://localhost:8010/health"
echo "  mailpit  http://localhost:8025  (SMTP on 1025)"
echo "  postgres localhost:5432 (findparts/findparts)"
echo "  frontend cd findparts-frontend && npm run dev"