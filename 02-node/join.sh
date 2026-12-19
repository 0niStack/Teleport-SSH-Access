#!/usr/bin/env bash
# Run on VM2: install Teleport and join the cluster as an SSH node
set -euo pipefail
cd "$(dirname "$0")/.."
source .env

[[ -n "${JOIN_TOKEN:-}" ]] || { echo "Set JOIN_TOKEN in .env (make token on VM1)"; exit 1; }

if ! command -v teleport >/dev/null; then
  curl -fsSL https://goteleport.com/static/install.sh | sudo bash -s "${TELEPORT_VERSION}"
fi

if [[ -n "${ACME_EMAIL:-}" ]]; then
  sudo teleport node configure \
    --proxy="${PROXY_HOST}:443" \
    --token="${JOIN_TOKEN}" \
    --output=file:///etc/teleport.yaml
else
  [[ -n "${CA_PIN:-}" ]] || { echo "Lab mode: set CA_PIN in .env"; exit 1; }
  sudo teleport node configure \
    --proxy="${PROXY_IP}:443" \
    --token="${JOIN_TOKEN}" \
    --ca-pin="${CA_PIN}" \
    --output=file:///etc/teleport.yaml
fi

sudo systemctl enable --now teleport
sleep 3
sudo systemctl --no-pager status teleport | head -n 5
echo "Node started. Check from your laptop: tsh ls"
