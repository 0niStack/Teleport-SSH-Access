#!/usr/bin/env bash
# Run on VM1: install Teleport and configure auth + proxy
set -euo pipefail
cd "$(dirname "$0")/.."
source .env

if ! command -v teleport >/dev/null; then
  curl -fsSL https://cdn.teleport.dev/install.sh | sudo bash -s "${TELEPORT_VERSION#v}" oss
fi

if [[ -n "${ACME_EMAIL:-}" ]]; then
  # Production: Let's Encrypt, needs DNS + port 443 reachable
  sudo teleport configure \
    --acme --acme-email="${ACME_EMAIL}" \
    --cluster-name="${PROXY_HOST}" \
    -o file:///etc/teleport.yaml
else
  # Lab: self-signed cert on the VM's IP
  sudo teleport configure \
    --cluster-name="${PROXY_HOST}" \
    --public-addr="${PROXY_IP}:443" \
    -o file:///etc/teleport.yaml
fi

sudo systemctl enable --now teleport
sleep 3
sudo systemctl --no-pager status teleport | head -n 5
echo "Teleport proxy is up. Next: make create-user"
