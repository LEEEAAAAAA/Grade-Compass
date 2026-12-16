#!/usr/bin/env bash
set -euo pipefail
: "${SSH_HOST:?SSH_HOST fehlt}" "${SSH_USER:?SSH_USER fehlt}"
: "${SSH_PRIVATE_KEY:?SSH_PRIVATE_KEY fehlt}" "${SSH_KNOWN_HOSTS:?SSH_KNOWN_HOSTS fehlt}"
: "${REGISTRY_USER:?REGISTRY_USER fehlt}" "${REGISTRY_TOKEN:?REGISTRY_TOKEN fehlt}"
image=${1:?Image fehlt}
[[ $image =~ ^ghcr\.io/[a-z0-9._-]+/[a-z0-9._-]+/backend:[0-9a-f]{40}$ ]]
[[ $REGISTRY_USER =~ ^[a-zA-Z0-9_.-]+(\[bot\])?$ ]]
[[ $SSH_USER =~ ^[a-zA-Z_][a-zA-Z0-9_.-]*$ && $SSH_HOST =~ ^[a-zA-Z0-9][a-zA-Z0-9.-]*$ ]]

umask 077
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
printf '%s\n' "$SSH_PRIVATE_KEY" | tr -d '\r' >"$tmp/key"
printf '%s\n' "$SSH_KNOWN_HOSTS" | tr -d '\r' >"$tmp/hosts"
unset SSH_PRIVATE_KEY SSH_KNOWN_HOSTS
options=(-i "$tmp/key" -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=15
         -o "UserKnownHostsFile=$tmp/hosts" -o StrictHostKeyChecking=yes)
server="$SSH_USER@$SSH_HOST"
ssh "${options[@]}" "$server" 'set -eu
    mkdir -p "$HOME/grade-compass"
    cd "$HOME/grade-compass"
    test -s .env || { echo "Bitte zuerst ~/grade-compass/.env einrichten." >&2; exit 1; }
    docker compose version'
scp "${options[@]}" deploy/compose.yaml "$server:grade-compass/compose.next.yaml"
# Nur das kurzlebige Registry-Token geht über stdin. Docker-Login nach dem Pull entfernen.
printf '%s' "$REGISTRY_TOKEN" | ssh "${options[@]}" "$server" "
    set -eu
    cd \"\$HOME/grade-compass\"
    export BACKEND_IMAGE='$image'
    export DOCKER_CONFIG=\$(mktemp -d)
    trap 'rm -rf -- \"\$DOCKER_CONFIG\"' EXIT
    docker compose -f compose.next.yaml config -q </dev/null
    docker login ghcr.io -u '$REGISTRY_USER' --password-stdin
    docker compose -f compose.next.yaml pull backend
    mv compose.next.yaml compose.yaml
    docker compose up -d --wait --wait-timeout 100
    docker compose ps
"
