#!/usr/bin/env bash

set -euo pipefail

if [ -n "${1:-}" ]; then
  HOST="$1"
else
  read -rp "Hostname: " HOST
fi

HOST="${HOST// /}"

if sudo test -s /etc/opnix-token; then
  OP_SERVICE_ACCOUNT_TOKEN=$(sudo cat /etc/opnix-token)
else
  read -rs -p "Enter 1Password service account token: " OP_SERVICE_ACCOUNT_TOKEN
  echo
  printf '%s' "$OP_SERVICE_ACCOUNT_TOKEN" | sudo install -m 600 /dev/stdin /etc/opnix-token
fi
export OP_SERVICE_ACCOUNT_TOKEN

"$(dirname "$0")/secrets.sh"

EXTRA_ARGS=()
if [ "$HOST" = "container" ]; then
  EXTRA_ARGS+=(--option sandbox false)
fi

sudo nixos-rebuild boot --flake "/etc/nixos#$HOST" "${EXTRA_ARGS[@]}"
echo "Reboot"
