# Agent guidance

ScaleTail is a collection of Docker Compose stacks. Each directory in `services/` is one stack, which usually runs a self-hosted application behind a Tailscale sidecar container.

## Where the rules live

- [CONTRIBUTING.md](CONTRIBUTING.md): how to add, update, verify, and submit a service. Follow it.
- [templates/service-template/](templates/service-template/): the starting point for every service. Its comments explain each setting.
- [documentation/standard-setup.md](documentation/standard-setup.md): the shared setup. A service README lists only what differs, under "Deviations from the standard setup".
- [.github/workflows/](.github/workflows/): the Compose validation and Markdown lint that CI runs.

## Before you edit

- Read the service's `compose.yaml`, `.env`, and README, including "Deviations from the standard setup".
- Confirm ports, commands, volumes, variables, and health checks in the image's upstream docs.
- Preserve documented exceptions. Some stacks use other Compose service keys or container names, and other containers or `.env` values refer to those names.
- Keep changes focused on the requested service or documentation.
- For a new service, check the 250-star minimum in [CONTRIBUTING.md](CONTRIBUTING.md#add-a-service). Pull requests opened before December 22, 2026 do not need to meet it.
- Apply the rules to new stacks and to the parts of an existing stack that you change. Existing stacks are brought in line over time, so do not fix the rest of a stack unless that is the task.

## Files that change together

- Add, rename, or remove a service: the `services/<name>/` directory and its row in the root `README.md`. Write the name as its makers write it, in the row and as the title of the service README. The directory and `SERVICE` are that name in lowercase, with a hyphen between the words and for every other character, such as `pi-hole` for Pi-hole. When the application rejects a hyphen in `SERVICE`, as Twake Workplace does, `SERVICE` is the directory name without hyphens: add the directory to `no_hyphen_service` in `.github/scripts/check-service-list.sh` and document it under "Deviations from the standard setup". A renamed directory or `SERVICE` needs an "Upgrading" section and a row in [documentation/renamed-stacks.md](documentation/renamed-stacks.md). Insert a new row in alphabetical order by the bold name, ignoring case and with a space before any letter, and leave the other rows alone.
- Change a service or the root `README.md`: also `arcane-registry.json`, the template registry for [Arcane](services/arcane/README.md#scaletail-templates). It takes the name, description, and category of each stack from its row in the root `README.md`, and the icon from the `x-arcane` block in `compose.yaml`. Rebuild it from the repository root after `git add` with `python3 .github/scripts/build-arcane-registry.py`, and commit it when it changed. CI fails while it is out of date.
- Mark a service archived or unmaintained: move its row in the root `README.md` to "Archived and unmaintained", add the security notice from the template README to the service README, and rebuild `arcane-registry.json`, as [CONTRIBUTING.md](CONTRIBUTING.md#mark-a-service-as-archived-or-unmaintained) describes.
- Add a service: set the `x-arcane` icon to the PNG link of the service on [selfh.st/icons](https://selfh.st/icons), and check that the link opens. Remove the block when selfh.st has no icon.
- Make existing users act, such as with a new required secret, a moved volume, or a changed `SERVICE`: add an "Upgrading" section to the service README. `SERVICE` also names the Tailnet device, the containers, and most data folders.
- Change the template: also update `documentation/standard-setup.md` and `CONTRIBUTING.md` where they describe the same setting. Validate it from `templates/service-template/` with `SERVICE=dummy IMAGE_URL=dummy docker compose config --quiet`, because the template leaves both values empty.

## Secrets and local data

- Every `.env` file is tracked and published. Never commit an auth key, password, token, or other credential.
- Leave each secret empty in `.env`. When the stack cannot start without it, read it in `compose.yaml` as `${VAR:?Set VAR in .env}`, and add a `# Required:` comment above it in `.env` that says what to set, such as how to generate it. Keep `TS_AUTHKEY` optional, because only the first start needs it.
- Start test stacks from a copy outside the repository, such as `cp -R services/<name> /tmp/<name>`, and put real values only in the copy. A running stack writes `./config`, `./ts/state` (with the device key), and its data folders next to `compose.yaml`.
- Before you commit, run `git status` and stage only the files you meant to change.

## Verification

From each changed service directory, validate Compose. The command gives each required variable a dummy value, as CI does, so you do not edit `.env`:

```sh
env $(grep -ohE '\$\{[A-Za-z0-9_]+:\?' compose.yaml .env | sed -E 's/^\$\{//; s/:\?$/=dummy/' | sort -u) docker compose config --quiet
```

It must exit with status 0. CI fails on "variable is not set" warnings.

From the repository root, lint all Markdown with the rumdl version that `.github/workflows/linting.yml` pins in its `version:` input, and check your changes for whitespace errors:

```sh
version=$(sed -nE 's/.*version: "([0-9.]+)".*/\1/p' .github/workflows/linting.yml)
uvx "rumdl@$version" check --config .markdownlint.yml .
git diff --check origin/main
```

Without `uv`, download that version from the [rumdl releases](https://github.com/rvben/rumdl/releases) and run `rumdl check --config .markdownlint.yml .`.

Rebuild `arcane-registry.json` with `python3 .github/scripts/build-arcane-registry.py`, and commit it when it changed.

Lint the whole tree, because renaming a service breaks a link in the root `README.md`. `git diff --check origin/main` also covers staged and committed changes, but not untracked files, so stage new files first. In a fork, compare with the `main` branch of this repository instead, for example `upstream/main`.

When you have an auth key, start the copied stack and test its main function through the Tailnet. Run each health check command in its container with `docker exec`.

Report the checks you ran. State any checks that credentials, hardware, permissions, or unavailable tools prevented.

## Pull requests

- Title the pull request `Service: what changes`, such as `Umami: new service`. For several services, list them or use `All services:`. For other areas, use `CI:`, `Docs:`, or `Template:`.
- Fill in the [pull request template](.github/PULL_REQUEST_TEMPLATE.md). Maintainers apply the labels.
