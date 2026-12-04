#!/usr/bin/env bash
# Create (or rotate) the fleet SSH key that servers use to reach each other
# (modules/fleet-key.nix). Writes the public half to files/fleet-key.pub and the
# private half, sops-encrypted to the servers' age key, to fleet-secrets.yaml.
# The plaintext private key only ever exists in a private temp dir.
set -euo pipefail
cd "$(dirname "$0")/.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
chmod 700 "$tmp"

ssh-keygen -q -t ed25519 -N '' -C 'fleet@nikita-servers' -f "$tmp/id_fleet"
jq -n --rawfile key "$tmp/id_fleet" '{"fleet-ssh-key": $key}' >"$tmp/fleet.json"
sops encrypt --filename-override fleet-secrets.yaml \
  --input-type json --output-type yaml "$tmp/fleet.json" >fleet-secrets.yaml.new

if grep -q 'OPENSSH PRIVATE' fleet-secrets.yaml.new; then
  rm -f fleet-secrets.yaml.new
  echo "refusing: output is not encrypted" >&2
  exit 1
fi
mv fleet-secrets.yaml.new fleet-secrets.yaml
cp "$tmp/id_fleet.pub" files/fleet-key.pub
echo "fleet key: $(ssh-keygen -lf files/fleet-key.pub)"
