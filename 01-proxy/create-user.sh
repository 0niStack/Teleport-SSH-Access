#!/usr/bin/env bash
# Run on VM1: create the admin user (prints an invite link)
set -euo pipefail
cd "$(dirname "$0")/.."
source .env
sudo tctl users add "${TELEPORT_USER}" --roles=editor,access --logins="${TELEPORT_LOGINS}"
