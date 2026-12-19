#!/usr/bin/env bash
# Run on your laptop: log in and list nodes. Needs tsh installed.
set -euo pipefail
cd "$(dirname "$0")/.."
source .env

if [[ -n "${ACME_EMAIL:-}" ]]; then
  tsh login --proxy="${PROXY_HOST}:443" --user="${TELEPORT_USER}"
else
  tsh login --proxy="${PROXY_IP}:443" --user="${TELEPORT_USER}" --insecure
fi
tsh ls
