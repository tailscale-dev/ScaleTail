#!/usr/bin/env python3
"""List images and projects that need attention, as a Markdown report on stdout.

It reports image tags that no longer exist, tags without a new build for 180
days, exact versions that upstream has replaced, and projects that are archived
or have no commit for 11 months. Nothing is pulled: it reads registry metadata
and the GitHub API. Run it from the repository root, with gh logged in.
"""
import concurrent.futures
import datetime
import glob
import json
import os
import re
import subprocess
import time
import urllib.error
import urllib.request

STALE_DAYS = 180
ACCEPT = ", ".join([
    "application/vnd.oci.image.index.v1+json",
    "application/vnd.docker.distribution.manifest.list.v2+json",
    "application/vnd.oci.image.manifest.v1+json",
    "application/vnd.docker.distribution.manifest.v2+json"])


def get(url, **headers):
    request = urllib.request.Request(url, headers={"User-Agent": "scaletail-upstream-check", **headers})
    return json.load(urllib.request.urlopen(request, timeout=40))


def built(image):
    """Return the date of the last build of a tag, as YYYY-MM-DD."""
    if "@" in image:
        return "digest"
    first, _, rest = image.partition("/")
    registry, name = (first, rest) if "." in first and rest else ("docker.io", image)
    name, tag = name.rsplit(":", 1) if ":" in name else (name, "latest")
    if registry == "docker.io":
        name = name if "/" in name else f"library/{name}"
        return get(f"https://hub.docker.com/v2/repositories/{name}/tags/{tag}")["last_updated"][:10]
    base, auth = f"https://{registry}/v2/{name}", {}
    try:
        manifest = get(f"{base}/manifests/{tag}", Accept=ACCEPT)
    except urllib.error.HTTPError as error:
        if error.code != 401:
            raise
        challenge = dict(re.findall(r'(\w+)="([^"]*)"', error.headers["WWW-Authenticate"]))
        token = get(f"{challenge['realm']}?service={challenge.get('service', '')}&scope=repository:{name}:pull")
        auth = {"Authorization": "Bearer " + (token.get("token") or token["access_token"])}
        manifest = get(f"{base}/manifests/{tag}", Accept=ACCEPT, **auth)
    if "manifests" in manifest:
        entries = manifest["manifests"]
        entry = next((m for m in entries if m.get("platform", {}).get("architecture") == "amd64"), entries[0])
        manifest = get(f"{base}/manifests/{entry['digest']}", Accept=ACCEPT, **auth)
    return get(f"{base}/blobs/{manifest['config']['digest']}", **auth)["created"][:10]


def attempt(image):
    for pause in (15, 45, 0):
        try:
            return built(image)
        except urllib.error.HTTPError as error:
            if error.code == 404:
                return "missing"
        except Exception:  # one unreachable registry must not stop the report
            pass
        time.sleep(pause)
    return "unknown"


images, repos, apps = {}, {}, {}
for folder in sorted(glob.glob("services/*/")):
    stack = folder.split("/")[1]
    text = open(f"{folder}compose.yaml").read() + open(f"{folder}.env").read()
    dummy = {v: "dummy" for v in re.findall(r"\$\{([A-Za-z0-9_]+):\?", text)}
    config = subprocess.run(["docker", "compose", "config", "--format", "json"], cwd=folder,
                            env={**os.environ, **dummy}, capture_output=True, text=True, check=True)
    if match := re.search(r"^IMAGE_URL=([^\s#]+)", text, re.M):
        apps[match[1]] = stack
    for service in json.loads(config.stdout)["services"].values():
        if service.get("image"):
            images.setdefault(service["image"], set()).add(stack)
    links = open(f"{folder}README.md").read().split("\n## Links\n")[-1]
    if match := re.search(r"ource code[^\]]*\]\(https://github\.com/([\w.-]+)/([\w.-]+)", links):
        repos[stack] = match.groups()

readme = open("README.md").read()
listed = set(re.findall(r"\(services/([^)/]+)\)", readme.split("### Archived and unmaintained")[1].split("\n## ")[0]))

upstream, names = {}, list(repos)
for start in range(0, len(names), 50):
    part = names[start:start + 50]
    fields = "isArchived latestRelease{tagName publishedAt} defaultBranchRef{target{... on Commit{committedDate}}}"
    query = "{" + " ".join(f'r{i}:repository(owner:"{repos[n][0]}",name:"{repos[n][1]}"){{{fields}}}' for i, n in enumerate(part)) + "}"
    answer = subprocess.run(["gh", "api", "graphql", "-f", f"query={query}"], capture_output=True, text=True)
    data = (json.loads(answer.stdout or "{}").get("data") or {})
    upstream.update({n: data.get(f"r{i}") for i, n in enumerate(part)})

with concurrent.futures.ThreadPoolExecutor(3) as pool:
    dates = dict(zip(sorted(images), pool.map(attempt, sorted(images))))

limit = (datetime.date.today() - datetime.timedelta(days=STALE_DAYS)).isoformat()
rows = []
for image, date in sorted(dates.items(), key=lambda item: item[1]):
    stacks = sorted(images[image] - listed)
    release = (upstream.get(apps.get(image)) or {}).get("latestRelease") or {}
    newest = f"{release['tagName']} ({release['publishedAt'][:10]})" if release else ""
    tag = image.rsplit(":", 1)[-1].lstrip("v")
    outdated = newest and re.fullmatch(r"\d+\.\d+\.\d+", tag) and tag not in release["tagName"]
    if stacks and date != "unknown" and (outdated or date < limit or not date[0].isdigit()):
        rows.append(f"| `{image[:70]}` | {', '.join(stacks)} | {date} | {newest} |")
if rows:
    print(f"## Images to check\n\nNo new build of the tag for {STALE_DAYS} days, an exact version that upstream replaced, a digest pin, or a tag that is gone. "
          "Update the pin, or see \"Mark a service as archived or unmaintained\" in CONTRIBUTING.md.\n")
    print("| Image | Stack | Last build | Latest release of the application |\n| --- | --- | --- | --- |")
    print("\n".join(rows))
year = (datetime.date.today() - datetime.timedelta(days=330)).isoformat()
quiet = [f"- {n}: archived" if u["isArchived"] else f"- {n}: last commit {u['defaultBranchRef']['target']['committedDate'][:10]}"
         for n, u in sorted(upstream.items()) if u and n not in listed
         and (u["isArchived"] or u["defaultBranchRef"]["target"]["committedDate"][:10] < year)]
if quiet:
    print("\n## Projects that are archived or have no commit for 11 months\n\n" + "\n".join(quiet))
unknown = [image for image, date in dates.items() if date == "unknown"]
if unknown:
    print("\n## Not checked\n\nThe registry did not answer for: " + ", ".join(f"`{image}`" for image in unknown))
