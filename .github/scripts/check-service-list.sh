#!/usr/bin/env bash
# Every stack in services/ needs one row in the root README.md, every row
# links to a stack that exists, and the rows of each category stay in
# alphabetical order of the bold name, ignoring case (AGENTS.md, "Files that
# change together"). Every stack has compose.yaml, .env, and README.md, and the
# README uses the headings of the template in order (CONTRIBUTING.md, "Complete
# the service README"). Run it from the repository root.
set -euo pipefail

status=0
heading_order='At a glance\|Before you start\|Deviations from the standard setup\|First run(\|Configuration)?(\|Troubleshooting)?(\|Upgrading)?\|Links'
# The rows of the service list start with "| **". Links to a stack elsewhere
# in README.md do not count as rows.
links=$(grep -E '^\| \*\*' README.md | grep -oE '\]\(/?services/[^)/]+/?\)' | sed -E 's#^\]\(/?services/##; s#/?\)$##')
for dir in services/*/; do
  name=${dir#services/}
  name=${name%/}
  if ! grep -qxF "$name" <<<"$links"; then
    echo "::error file=README.md::services/${name} has no row in README.md"
    status=1
  fi
  for file in compose.yaml .env README.md; do
    if [ ! -f "${dir}${file}" ]; then
      echo "::error file=${dir}${file}::services/${name} has no ${file}"
      status=1
    fi
  done
  if [ -f "${dir}README.md" ]; then
    # Skip fenced code blocks: ``` or ~~~, indented by up to three spaces.
    headings=$(awk '
      { line = $0; sub(/^ ? ? ?/, "", line) }
      fence != "" { if (line ~ ("^" fence char "*[ \t]*$")) fence = ""; next }
      match(line, /^(```+|~~~+)/) { fence = substr(line, 1, RLENGTH); char = substr(fence, 1, 1); next }
      /^## / { sub(/^## /, ""); print }
    ' "${dir}README.md" | paste -sd '|' -)
    if ! grep -qxE "$heading_order" <<<"$headings"; then
      echo "::error file=${dir}README.md::The level-two headings must be those of templates/service-template/README.md, in order, with only Configuration, Troubleshooting, and Upgrading added before Links. Found: ${headings//|/, }"
      status=1
    fi
  fi
done

while IFS= read -r name; do
  if [ ! -d "services/${name}" ]; then
    echo "::error file=README.md::README.md has a row for services/${name}, which does not exist"
    status=1
  fi
done < <(sort -u <<<"$links")
while IFS= read -r name; do
  echo "::error file=README.md::services/${name} has more than one row in README.md"
  status=1
done < <(sort <<<"$links" | uniq -d)

# Names (AGENTS.md, "Files that change together"): the bold name of a row is
# the name as its makers write it and the title of the service README. The
# directory and SERVICE in .env are that name in lowercase, with a hyphen
# between the words and for every other character. A stack whose application
# rejects a hyphen in SERVICE uses the directory name without hyphens instead,
# and documents it under "Deviations from the standard setup".
no_hyphen_service="twake-workplace"
while IFS=$'\t' read -r name dir; do
  slug=$(tr '[:upper:]' '[:lower:]' <<<"$name" | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//')
  if [ "$dir" != "$slug" ]; then
    echo "::error file=README.md::The directory of \"${name}\" must be services/${slug}, not services/${dir}. See documentation/renamed-stacks.md to rename a stack."
    status=1
  fi
  [ -d "services/${dir}" ] || continue
  service=$(sed -nE 's/^SERVICE=([^ #]*).*/\1/p' "services/${dir}/.env" 2>/dev/null | head -n 1)
  expected=$dir
  what="the name of the directory"
  case " $no_hyphen_service " in
    *" $dir "*)
      expected=${dir//-/}
      what="the name of the directory without hyphens"
      ;;
  esac
  if [ "$service" != "$expected" ]; then
    echo "::error file=services/${dir}/.env::SERVICE must be ${expected}, ${what}, not ${service:-empty}"
    status=1
  fi
  title=$(sed -nE '1s/^# //p' "services/${dir}/README.md" 2>/dev/null)
  if [ "$title" != "$name" ]; then
    echo "::error file=services/${dir}/README.md::The title must be \"${name}\", the name in README.md, not \"${title}\""
    status=1
  fi
done < <(grep -E '^\| \*\*' README.md | sed -nE 's/^\| \*\*([^*]+)\*\*.*\]\(\/?services\/([^)/]+)\/?\).*/\1\t\2/p')

while IFS= read -r line; do
  echo "::error file=README.md::${line}"
  status=1
done < <(LC_ALL=C awk '
  /^#+ / { prev = "" }
  /^\| \*\*/ {
    n = $0; sub(/^\| \*\*/, "", n); sub(/\*\*.*/, "", n)
    l = tolower(n)
    if (prev != "" && l < prev) print "\"" n "\" is not in alphabetical order (after \"" prev "\")"
    prev = l
  }' README.md)

# The line that opens a category, "<summary><b>17 services</b>", states the
# number of its rows.
while IFS= read -r line; do
  echo "::error file=README.md::${line}"
  status=1
done < <(awk '
  function check() { if (rows != count) print "\"" category "\" has " rows " rows. Write \"<b>" rows " services</b>\" in its <summary> line, not \"" count "\"" }
  /^##+ / { check(); category = $0; sub(/^#+ /, "", category); rows = count = 0 }
  /^<summary><b>[0-9]+ services<\/b>/ { count = $0; gsub(/^<summary><b>| .*/, "", count) }
  /^\| \*\*/ { rows++ }
  END { check() }' README.md)

exit "$status"
