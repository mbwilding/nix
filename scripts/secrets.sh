#!/usr/bin/env bash
# Stages the non-credential identifiers Nix needs at eval time into the locked
# `secrets` flake input. Credentials are fetched at runtime by opnix.

set -euo pipefail

nix_dir="$HOME/.local/share/nix-secrets"

if ! command -v op >/dev/null || ! command -v jq >/dev/null; then
  NIXPKGS_ALLOW_UNFREE=1 exec nix-shell --extra-experimental-features flakes \
    -p _1password-cli jq --run "$(printf '%q ' "$0" "$@")"
fi

if [[ -z "${OP_SERVICE_ACCOUNT_TOKEN:-}" ]]; then
  if [[ -r /etc/opnix-token ]]; then
    OP_SERVICE_ACCOUNT_TOKEN=$(</etc/opnix-token)
  else
    read -rs -p "Enter service account token: " OP_SERVICE_ACCOUNT_TOKEN
    echo
  fi
  export OP_SERVICE_ACCOUNT_TOKEN
fi

# key|item|field
fields=(
  "workName|Work Info|name"
  "workNameAlt|Work Info|nameAlt"
  "workId|Work Info|id"
  "workEmailName|Work Info|emailName"
  "workEmailId|Work Info|emailId"
  "githubWorkUsername|GitHub Work|username"
  "wifiHomeSsid|Wifi Home|network name"
  "wifiParentsSsid|Wifi Parents|network name"
  "wireguardPublicKey|Home|wireguardPublicKey"
  "wireguardEndpoint|Home|wireguardEndpoint"
  "vpsIp|VPS|ip"
  "workGatewayUdmPublicKey|Work Gateway|udmPublicKey"
  "voipUsername|Voip|username"
  "personalPublicKey|personal|public key"
  "workPublicKey|work|public key"
  "aurPublicKey|aur|public key"
)

# key|item|field|jq filter (drops values opnix provides at runtime)
json_fields=(
  "aws|AWS|json|del(.personal.id, .personal.secret)"
  "databases|Databases|json|del(.devl.password)"
  "packages|Packages|json|."
)

identity='{}'
failures=()

for entry in "${fields[@]}"; do
  IFS='|' read -r key item field <<< "$entry"
  if value=$(op read "op://Vault/$item/$field"); then
    identity=$(jq --arg k "$key" --arg v "$value" '.[$k] = $v' <<< "$identity")
    echo "OK: $item ($field)"
  else
    failures+=("$item ($field)")
    echo "FAIL: $item ($field)" >&2
  fi
done

for entry in "${json_fields[@]}"; do
  IFS='|' read -r key item field filter <<< "$entry"
  if value=$(op read "op://Vault/$item/$field" | jq -c "$filter"); then
    identity=$(jq --arg k "$key" --argjson v "$value" '.[$k] = $v' <<< "$identity")
    echo "OK: $item ($field)"
  else
    failures+=("$item ($field)")
    echo "FAIL: $item ($field)" >&2
  fi
done

if [[ ${#failures[@]} -gt 0 ]]; then
  printf '\nFailed (%d):\n' "${#failures[@]}" >&2
  printf '  - %s\n' "${failures[@]}" >&2
  exit 1
fi

tmp=$(mktemp -d "$nix_dir.XXXXXX")
printf '%s\n' "$identity" > "$tmp/identity.json"
chmod -R go-rwx "$tmp"
rm -rf "$nix_dir"
mv "$tmp" "$nix_dir"
echo "Staged $nix_dir/identity.json"

if [[ -f /etc/nixos/flake.nix ]]; then
  nix flake update secrets --flake /etc/nixos
fi
