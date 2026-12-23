#!/usr/bin/env bash
# Run the checks that CI runs on a pull request, from the repository root:
#   bash .github/scripts/check.sh
# It rebuilds arcane-registry.json; commit the file when it changed. It needs
# Docker Compose, jq, Python 3, and uv (for rumdl).
set -uo pipefail

failed=()
run() {
  echo "== $1"
  shift
  "$@" || failed+=("$*")
}
rumdl_version=$(sed -nE 's/.*version: "([0-9.]+)".*/\1/p' .github/workflows/linting.yml)
run "Service list" bash .github/scripts/check-service-list.sh
run "Arcane registry" python3 .github/scripts/build-arcane-registry.py
run "Compose files" bash .github/scripts/check-compose.sh
run "Sidecar" bash .github/scripts/check-sidecar.sh
run "Markdown" uvx "rumdl@$rumdl_version" check --config .markdownlint.yml .
run "Whitespace" git diff --check "${BASE:-origin/main}"

if [ ${#failed[@]} -gt 0 ]; then
  printf 'Failed: %s\n' "${failed[@]}"
  exit 1
fi
echo "All checks passed."
