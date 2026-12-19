#!/usr/bin/env bash
# Run on VM1: create a 1h node join token
set -euo pipefail
sudo tctl tokens add --type=node --ttl=1h
echo
echo "Lab mode only: CA pin ->"
sudo tctl status | grep -i "CA pin" || true
