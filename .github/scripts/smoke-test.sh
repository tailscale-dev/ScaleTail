#!/usr/bin/env bash
# Start stacks without Tailscale, and wait until every container is healthy:
#   bash .github/scripts/smoke-test.sh gotify umami
# A stand-in replaces the sidecar, so no auth key is needed and no device joins
# a tailnet. The test shows that the images start and that the health checks
# work. It does not test Tailscale Serve or anything that needs a tailnet.
# Run it from the repository root. It works on a copy in a temporary folder.
set -euo pipefail

start() { # in the copy of one stack
  cat > compose.override.yaml <<'YAML'
services:
  tailscale:
    image: busybox:1.37
    command: ["sleep", "infinity"]
    healthcheck: !override
      test: ["CMD", "true"]
      interval: 1s
    environment: !reset []
    configs: !reset []
    volumes: !reset []
    devices: !reset []
    cap_add: !reset []
    ports: !reset []
    dns: !reset []
YAML
  # Fill in the required variables. Secrets share one random value, because some
  # stacks need the same password in two variables.
  value=$(openssl rand -hex 32)
  # Replace placeholders such as <YOUR-TAILNET>, which make an address invalid.
  sed -i -E '/^[^#]/s/<[A-Za-z_ -]+>/example/g' .env
  while IFS= read -r v; do
    case $v in
      *EMAIL*) new=admin@example.com ;;
      *TAILNET*) new=example ;;
      *HOSTNAME* | *DOMAIN*) new=stack.example.com ;;
      *URL*) new=https://stack.example.com ;;
      # These applications stop when the key does not have the length or the form they need.
      APP_KEY) new=base64:$(openssl rand -base64 32) ;;
      ENCRYPTION_SECRET) new=$(openssl rand -hex 16) ;;
      SEMAPHORE_ACCESS_KEY_ENCRYPTION) new=$(openssl rand -base64 32) ;;
      *) new=$value ;;
    esac
    sed -i "s|^${v}=.*|${v}=${new}|" .env
  done < <(grep -ohE '\$\{[A-Za-z0-9_]+:\?' compose.yaml .env | sed -E 's/^\$\{//; s/:\?$//' | sort -u)
  # Some images run as their own user and need a data folder that they can write.
  docker compose config --format json \
    | jq -r --arg here "$PWD/" '.services[].volumes[]? | select(.type == "bind") | .source | select(startswith($here))' \
    | while IFS= read -r folder; do [ -e "$folder" ] || { mkdir -p "$folder" && chmod 777 "$folder"; }; done
  docker compose pull --quiet && docker compose up --detach --wait --wait-timeout 300
}

root=$PWD
status=0
for name in "$@"; do
  work=$(mktemp -d)
  cp -R "${root}/services/${name}" "${work}/${name}"
  cd "${work}/${name}"
  export COMPOSE_PROJECT_NAME="smoke-${name}"
  if (start); then
    echo "services/${name}: healthy"
  else
    echo "::error file=services/${name}/compose.yaml::services/${name} does not become healthy without Tailscale. See the logs above."
    docker compose ps --all
    docker compose logs --tail=40
    status=1
  fi
  docker compose down --volumes --remove-orphans > /dev/null 2>&1 || true
  # Free the disk of the GitHub runner. On your own machine, the images stay.
  if [ -n "${GITHUB_ACTIONS:-}" ]; then docker system prune --all --force > /dev/null; fi
done
exit "$status"
