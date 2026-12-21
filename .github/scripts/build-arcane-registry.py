#!/usr/bin/env python3
"""Write arcane-registry.json, the Arcane template registry of ScaleTail.

Run it from the repository root, after git add, whenever you change a stack
or README.md, and commit the file when it changed. Name, description, and
category come from the service rows in README.md, and the icon from the
x-arcane block in compose.yaml. Templates point to the files on main, so other
changes to compose.yaml and .env reach Arcane without a new registry. Arcane
copies only compose.yaml and .env into a project, so stacks that need other
files are left out, and so are the Arcane stacks themselves.
"""
import hashlib
import json
import re
import subprocess
import sys

OUTPUT = "arcane-registry.json"
REPO = "https://github.com/tailscale-dev/ScaleTail"
RAW = "https://raw.githubusercontent.com/tailscale-dev/ScaleTail/main/services"
SKIP = {"arcane", "arcane-agent"}
# Category in README.md -> tag. Arcane's community registry uses the same tags,
# except "unmaintained", which marks the stacks that get no upstream fixes.
TAGS = {
    "Networking and security": "networking",
    "Media and entertainment": "media",
    "Productivity and collaboration": "productivity",
    "Dashboards and visualization": "dashboard",
    "Development tools": "development",
    "Monitoring and analytics": "monitoring",
    "Smart home": "home-automation",
    "Utilities": "tools",
    "Food and wellness": "household",
    "Archived and unmaintained": "unmaintained",
}
ROW = re.compile(r"^\| \*\*(.+?)\*\* *\| *(.+?) *\| .*\]\(/?services/([^)/]+)/?\)")
SLUG = re.compile(r"^[a-z0-9-]+$")
# The icon line of the x-arcane block at the top of compose.yaml.
ICON = re.compile(r"^x-arcane:\n(?:  .*\n)*?  icon: *(\S+)", re.M)


def fail(message):
    print(f"::error file={OUTPUT}::{message}")
    sys.exit(1)


def plain(text):
    """Drop Markdown links and code marks from a README description."""
    return re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text).replace("`", "")


rows, category = {}, None
for line in open("README.md", encoding="utf-8"):
    if line.startswith("### "):
        category = line[4:].strip()
    elif match := ROW.match(line):
        description = plain(match[2])
        if category == "Archived and unmaintained":
            # Arcane shows the description, not the Status column, so put the
            # status in front of it: "Archived." or "Unmaintained: no new ...".
            status = line.split("|")[3].strip()
            prefix = "Archived" if status == "Archived" else "Unmaintained: " + status[0].lower() + status[1:]
            description = f"{prefix}. {description}"
        rows[match[3]] = (match[1], description, category)

files = {}
tracked = subprocess.run(["git", "ls-files", "services"], capture_output=True, text=True, check=True)
for path in tracked.stdout.splitlines():
    _, name, rest = path.split("/", 2)
    files.setdefault(name, []).append(rest)

templates, left_out = [], []
for name in sorted(files):
    if "compose.yaml" not in files[name]:
        fail(f"services/{name} has no compose.yaml")
    extra = [f for f in files[name] if f not in ("compose.yaml", ".env", "README.md") and not f.startswith("images/")]
    compose = open(f"services/{name}/compose.yaml", encoding="utf-8").read()
    if name in SKIP or extra or re.search(r"^\s+build:", compose, re.M):
        left_out.append(name)
        continue
    if name not in rows:
        fail(f"services/{name} has no row in README.md")
    if not SLUG.match(name):
        fail(f"services/{name}: Arcane needs a folder name of lowercase letters, digits, and hyphens")
    title, description, category = rows[name]
    if category not in TAGS:
        fail(f'README.md category "{category}" has no tag. Add it to TAGS in .github/scripts/build-arcane-registry.py')
    tags = ["tailscale", TAGS[category]]
    icon = match[1] if (match := ICON.search(compose)) else ""
    if icon and (not icon.startswith("https://") or "/my-service." in icon):
        fail(f"services/{name}/compose.yaml: set the icon in the x-arcane block to the https link of an icon")
    # Required by the registry schema, unused by Arcane. It covers the entry only,
    # so that other edits to compose.yaml and .env leave this file unchanged.
    digest = hashlib.sha256("\n".join([name, title, description, icon, *tags]).encode()).hexdigest()
    templates.append({
        "id": name,
        "name": title,
        "description": description,
        "version": "1.0.0",
        "author": "ScaleTail",
        "compose_url": f"{RAW}/{name}/compose.yaml",
        "env_url": f"{RAW}/{name}/.env",
        "documentation_url": f"{REPO}/tree/main/services/{name}",
        **({"icon_url": icon} if icon else {}),
        "content_hash": digest,
        "tags": tags,
    })

registry = {
    "$schema": "https://registry.getarcane.app/schema.json",
    "name": "ScaleTail",
    "description": "Self-hosted applications that join your tailnet through a Tailscale sidecar.",
    "version": "1.0.0",
    "author": "ScaleTail",
    "url": REPO,
    "templates": templates,
}
with open(OUTPUT, "w", encoding="utf-8") as out:
    out.write(json.dumps(registry, indent=2, ensure_ascii=False) + "\n")
print(f"Templates: {len(templates)}")
print(f"Left out: {', '.join(left_out)}")
