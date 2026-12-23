#!/usr/bin/env bash
# Some stacks require the user to set their own secrets and stop with
# "required variable X is missing". Supply a dummy value for those and
# retry, so that the rest of the file is still checked. The template
# leaves SERVICE and IMAGE_URL empty, so it starts with dummy values for
# both. A variable that compose.yaml uses but .env does not define
# ("The X variable is not set") is an error, and so is a required
# variable that .env does not list or a Serve configuration that is not
# valid JSON. Compose leaves a config that no service uses out of its
# output, so a second pass without interpolation reads those. Run it from the
# repository root, for all stacks or for the directories you name.
set -eo pipefail

docker compose version
status=0
[ $# -gt 0 ] || set -- services/*/ templates/service-template/
for dir in "$@"; do
  dir=${dir%/}/
  vars=()
  if [ "$dir" = templates/service-template/ ]; then
    vars=(SERVICE IMAGE_URL)
  fi
  ok=0
  for _ in $(seq 1 30); do
    if out=$(cd "$dir" && env "${vars[@]/%/=dummy}" docker compose config --quiet 2>&1); then
      ok=1
      unset_vars=$(sed -nE 's/.*The \\?"([A-Za-z0-9_]+)\\?" variable is not set.*/\1/p' <<<"$out" | sort -u | paste -sd' ' -)
      if [ -n "$unset_vars" ]; then
        echo "::error file=${dir}compose.yaml::Used in compose.yaml but not defined in ${dir}.env: ${unset_vars}"
        status=1
      fi
      for v in "${vars[@]}"; do
        grep -qE "^${v}=" "${dir}.env" || { echo "::error file=${dir}compose.yaml::${v} is required but not listed in ${dir}.env"; status=1; }
      done
      if ! (cd "$dir" && env "${vars[@]/%/=dummy}" docker compose config --format json 2>/dev/null \
          | jq -r '(.configs // {}) | to_entries[] | select(.key | startswith("ts-serve")) | .value.content' \
          | jq empty); then
        echo "::error file=${dir}compose.yaml::The Tailscale Serve configuration is not valid JSON"
        status=1
      fi
      used=$(cd "$dir" && env "${vars[@]/%/=dummy}" docker compose config --format json 2>/dev/null \
          | jq -c '[(.configs // {}) | keys[] | select(startswith("ts-serve"))]') || used='[]'
      raw=$(cd "$dir" && env "${vars[@]/%/=dummy}" docker compose config --no-interpolate --format json 2>/dev/null) || raw='{}'
      while read -r name; do
        if ! jq -r --arg n "$name" '.configs[$n].content' <<<"$raw" | jq empty; then
          echo "::error file=${dir}compose.yaml::The Tailscale Serve configuration ${name}, which the stack does not use by default, is not valid JSON"
          status=1
        fi
      done < <(jq -r --argjson used "$used" '(.configs // {}) | keys[] | select(startswith("ts-serve")) | select(. as $k | $used | index($k) | not)' <<<"$raw")
      break
    fi
    missing=$(grep -oE 'required variable [A-Za-z0-9_]+' <<<"$out" | awk '{print $3}' | sort -u | grep -vxFf <(printf '%s\n' "${vars[@]}") || true)
    if [ -z "$missing" ]; then
      echo "::error file=${dir}compose.yaml::docker compose config failed in ${dir}"
      echo "$out"
      status=1
      ok=2
      break
    fi
    mapfile -t new <<<"$missing"
    vars+=("${new[@]}")
  done
  if [ "$ok" = 0 ]; then
    echo "::error file=${dir}compose.yaml::too many required variables in ${dir}"
    status=1
  fi
done
exit "$status"
