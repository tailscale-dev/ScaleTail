#!/usr/bin/env bash
# A container that shares the network of another service, such as the
# Tailscale sidecar, depends on that service with restart: true, and the
# service has a health check. The application waits until it is healthy
# (CONTRIBUTING.md, "Adapt compose.yaml"). The sidecar keeps the image and the
# settings of the template, Funnel stays off, every image has a tag, and no
# auth key is committed. Run it from the repository root.
set -euo pipefail

status=0
# The value is not printed: it may be a working key.
while IFS= read -r file; do
  echo "::error file=${file}::This file contains a Tailscale auth key. Revoke the key on https://console.tailscale.com/admin/settings/keys, then remove it."
  status=1
done < <(git grep -lE 'tskey-[a-z]+-[A-Za-z0-9]+-[A-Za-z0-9]+' || true)
# A Serve configuration can also be a separate file.
while IFS= read -r file; do
  if jq -e '[.. | objects | .AllowFunnel | objects | .[]] | any' "$file" > /dev/null 2>&1; then
    echo "::error file=${file}::This file turns on Tailscale Funnel. Keep AllowFunnel false."
    status=1
  fi
done < <(git grep -l AllowFunnel -- '*.json' || true)

for dir in services/*/ templates/service-template/; do
  vars=$(grep -ohE '\$\{[A-Za-z0-9_]+:\?' "${dir}compose.yaml" "${dir}.env" | sed -E 's/^\$\{//; s/:\?$/=dummy/' | sort -u || true)
  if [ "$dir" = templates/service-template/ ]; then
    vars+=" SERVICE=dummy IMAGE_URL=dummy"
  fi
  if ! grep -qE '^TS_AUTHKEY=[[:space:]]*$' "${dir}.env"; then
    echo "::error file=${dir}.env::TS_AUTHKEY must be listed and empty"
    status=1
  fi
  # shellcheck disable=SC2086 # one word per variable
  if ! json=$(cd "$dir" && env $vars docker compose --profile '*' config --format json 2>/dev/null); then
    echo "::warning file=${dir}compose.yaml::Not checked, because docker compose config fails. The step \"Run docker compose config\" shows why."
    continue
  fi
  while IFS= read -r message; do
    echo "::error file=${dir}compose.yaml::${message}"
    status=1
  done < <(jq -r '
    .services as $s
    | $s | to_entries[] | .key as $name | .value as $svc
    | ($svc.network_mode // "") | select(startswith("service:")) | ltrimstr("service:") as $x
    | ($svc.depends_on[$x] // {}) as $dep
    | ($s[$x].healthcheck // {disable: true}) as $hc
    | (if $hc.disable == true or $hc.test[0] == "NONE"
        then "\($x) has no health check, but \($name) uses its network. Keep the health check of \($x)." else empty end),
      (if $dep.restart != true
        then "\($name) uses the network of \($x). Add depends_on: \($x): restart: true to \($name)." else empty end),
      (if $name == "application" and $dep.condition != "service_healthy"
        then "application uses the network of \($x). Add depends_on: \($x): condition: service_healthy to application." else empty end)
  ' <<<"$json")
  while IFS= read -r message; do
    echo "::error file=${dir}compose.yaml::${message}"
    status=1
  done < <(jq -r '
    (.services | to_entries[] | .key as $name | .value as $svc | ($svc.image // "") as $image
      | (if $image != "" and $image != "dummy" and ($image | test("@|:[^/]+$") | not)
          then "\($name) uses the image \($image) without a tag. Write the tag, such as :latest." else empty end),
        (if $name == "tailscale" or ($image | test("(^|/)tailscale/tailscale(:|@|$)"))
          then
            (if $image != "tailscale/tailscale:stable" then "\($name) must use tailscale/tailscale:stable, not \($image)." else empty end),
            ({TS_USERSPACE: "false", TS_AUTH_ONCE: "true", TS_ENABLE_HEALTH_CHECK: "true", TS_BOOT_TIMEOUT: "24h"}
              | to_entries[] | select(($svc.environment // {})[.key] != .value)
              | "\($name) must set \(.key)=\(.value), as the template does.")
          else empty end)),
    ((.configs // {}) | to_entries[] | .key as $name
      | (.value.content | try fromjson catch {}) | objects | .AllowFunnel | objects | to_entries[] | select(.value == true)
      | "\($name) turns on Tailscale Funnel for \(.key). Keep AllowFunnel false.")
  ' <<<"$json")
done

exit "$status"
