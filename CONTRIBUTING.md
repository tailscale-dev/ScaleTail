# Contributing to ScaleTail

Thanks for helping improve these Tailscale sidecar examples.

The rules on this page apply to new stacks and to the parts of an existing
stack that you change. Existing stacks are brought in line over time, so you
do not have to fix the rest of a stack that you touch.

## Add a service

From December 22, 2026, a new service needs at least 250 stars on the forge
that hosts its source code, such as GitHub, Codeberg, or GitLab. For
closed-source software, the maintainers decide. Services that were already in
the repository on that date, and pull requests opened before it, do not need
to meet this minimum.

1. Copy the service template from the repository root. Replace `my-service` with your service name:

   ```sh
   cp -R templates/service-template services/my-service
   ```

   This command includes the hidden `.env` file. Write the name of the service
   as its makers write it, such as "Pi-hole" or "copyparty", and name the
   directory after it in lowercase, with a hyphen between the words and for
   every other character, such as `pi-hole`, `uptime-kuma`, or
   `changedetection-io`. CI checks that the directory matches the name in the
   root `README.md`.

2. Update `.env`.

   Set `SERVICE` to the directory name. When the application rejects a hyphen
   in it, leave the hyphens out, add the directory to `no_hyphen_service` in
   `.github/scripts/check-service-list.sh`, and document it as a deviation, as
   for Twake Workplace. Set `IMAGE_URL`, `SERVICEPORT`, and the application
   variables. Define every variable that `compose.yaml` uses, unless it has a
   default such as `${VAR:-value}`. Put comments on their own line:
   `VAR= # note` sets `VAR` to `# note`.

   `.env` is published with the repository. Never commit a working auth key,
   password, token, or other credential. Leave each secret empty. When the stack
   cannot start without it, require it in `compose.yaml`:

   ```yaml
   - DB_PASSWORD=${DB_PASSWORD:?Set DB_PASSWORD in .env}
   ```

   Compose then stops with an error until the user sets a value. Above the
   empty variable in `.env`, add a comment that starts with `# Required:` and
   says what to set, such as
   `# Required: signs the sessions. Generate it with: openssl rand -hex 32`.
   Keep `TS_AUTHKEY` and optional secrets without `:?`.

   When the application needs its own address, use the variable `TAILNET_NAME`
   for the part between the service name and `.ts.net`, such as `tail1234`.
   Leave it empty in `.env`, with a `# Required:` comment, and build the address
   in `compose.yaml`:

   ```yaml
   - APP_URL=https://${SERVICE}.${TAILNET_NAME:?Set TAILNET_NAME in .env}.ts.net
   ```

   Do not use a placeholder such as `<YOUR-TAILNET>`. The stack starts with it,
   and the application then fails without a clear error.

3. Adapt `compose.yaml`.

   - Keep the Compose service keys `tailscale` and `application`.
   - Name the containers `tailscale-${SERVICE}` and `app-${SERVICE}`, unless the
     stack documents a deviation under "Deviations from the standard setup".
   - Keep `network_mode: service:tailscale` on the application.
   - Keep the application's health-based dependency on `tailscale`, with
     `restart: true`. Every other container that depends on `tailscale` and
     uses its network needs `restart: true` too.
   - Add all required persistent volumes.
   - Add required devices and capabilities explicitly.
   - When the stack needs another Compose service key or container name, more
     than one application container, or none, list the difference and the
     reason under "Deviations from the standard setup". Prefer
     `app-${SERVICE}-<role>` for extra containers, such as `app-${SERVICE}-db`.
   - Pass `PUID` and `PGID` only when the image reads them, such as LinuxServer.io
     images. Pass `TZ` when the image reads it. Keep `TZ` in `.env` in every
     stack.
   - Pass variables to a container under `environment`. Avoid `env_file: .env`:
     it gives the container every variable in `.env`, including `TS_AUTHKEY`.
     When a container must load `.env`, for example to follow the upstream
     Compose file, add `TS_AUTHKEY=` to its `environment`, as for Immich, and
     list the `env_file` under "Deviations from the standard setup".
   - Write the image tag explicitly and use the tag upstream recommends. Pin
     databases, caches, and search engines to a major or major.minor tag. When
     you pin an exact version, say why in a comment. Keep the Tailscale sidecar
     on `tailscale/tailscale:stable`, as the template does.
   - Keep application data under `./${SERVICE}-data/`, so that `.gitignore`
     covers it. A file that the repository must track inside such a folder
     needs its own exception in `.gitignore`, as for Dashy and Dozzle.
   - Set the icon in the `x-arcane` block at the top. Search the service on
     [selfh.st/icons](https://selfh.st/icons), and replace `my-service` in the
     link with the name of its icon, such as
     `https://cdn.jsdelivr.net/gh/selfhst/icons/png/uptime-kuma.png`. Open the
     link to check that it shows the icon. When selfh.st has no icon for the
     service, remove the block.

4. Set the Serve proxy to the application's internal port.

   Hard-code the port in the Serve JSON. Do not use `${SERVICEPORT}`: it is
   meant for the optional LAN `ports` block and can differ from the port that
   Serve must proxy to. Keep runtime variables escaped, such as
   `$${TS_CERT_DOMAIN}`.

   Keep the `ports` block commented for Tailnet-only access. Write the
   application's internal port on the right, such as `${SERVICEPORT}:80`, so
   that a user can choose another `SERVICEPORT`. Document any LAN port you
   expose. When nothing in the stack uses Tailscale Serve, remove the
   Serve configuration: the `TS_SERVE_CONFIG` line, the `configs` entry of the
   `tailscale` service, and the top-level `configs` block.

5. Configure the application's health check.

   Use the first option that the image supports.

   1. When the image defines its own `HEALTHCHECK`, omit the block and add a
      `# Healthcheck: defined by the image (...)` comment that names the
      command or what it checks. Override the image's check only when it does
      not work with the stack, and say why in a comment.
   2. Call an application endpoint with a client that ships with the image.
   3. Run a health command that ships with the image.
   4. Check a fixed process name with `pidof` or `pgrep -x`, when the
      container has no endpoint or the image has no HTTP client. `pgrep -x`
      matches at most 15 characters of the process name. When the process
      name is generic, such as `python`, use `pgrep -f` with a fixed pattern.
   5. When the image has no shell, HTTP client, or health command, no check
      is possible. Omit the block and add a `# Healthcheck: none possible ...`
      comment that names the reason.

   Use the comment text from the template's `compose.yaml`, which covers the
   same options, the database case, and the no-check cases. Run the command
   inside the running container before you commit it. Keep the Tailscale health
   check.

6. Complete the service README.

   Every service README uses the headings of the template, in the same order.
   Do not rename them, and add no headings other than the optional sections
   below, so that every service reads the same way. Replace the placeholders in
   capitals.

   - **Introduction.** The paragraph under the title. Say what the service does
     in one or two sentences and link to the upstream project. Leave feature
     lists to upstream.
   - **At a glance.** Give the Tailnet address, the port that Tailscale Serve
     forwards to, the image, and the data paths on the host. Add a row for
     each further port that users connect to, such as DNS or SMTP. Write `None`
     for the web interface when there is none, and add an `API` row when Serve
     publishes an API.
   - **Before you start.** List only what the Quick Start does not cover:
     values that must change in `.env`, secrets to generate, folders to
     create, and required host groups or devices. List every required secret
     and say that Compose stops with an error until it is set.
   - **Deviations from the standard setup.** List every difference from
     [the standard setup](documentation/standard-setup.md) and give the
     reason. Examples are extra containers, published host ports, a changed
     or removed Serve configuration, DNS settings, and added capabilities.
   - **First run.** Describe what the user does after the first start, such
     as creating the first account or finding a generated password. When there
     is nothing to do, write `Nothing to set up. Open the web interface.`
   - **Links.** Link to the upstream documentation and source code.

   When a section has nothing to report, keep the heading and the sentence
   from the template. A reader can then tell that the service follows the
   standard setup, and that the section was not forgotten.

   Add these optional sections between "First run" and "Links" when the
   service needs them, in this order:

   - **Configuration.** Optional settings that users commonly change.
   - **Troubleshooting.** Known errors and their solutions.
   - **Upgrading.** Required when a change makes existing users act, such as a
     new required secret, a moved data folder, or a changed `SERVICE`. Say what
     to do, as in [FossFLOW](services/fossflow/README.md#upgrading).

   State only what you confirmed in the Compose file, the upstream
   documentation, or a running stack. Put guidance that applies to more than
   one service in `documentation/` and link to it.

7. Add the service to the correct category in the root `README.md`.

   Write the bold name as the makers write it, and use the same name as the
   title of the service README. Insert the row in alphabetical order of the
   bold name, ignoring case. A space sorts before a letter, so "Open WebUI"
   comes before "OpenClaw". Then update the number of services in the
   `<summary>` line above the table.

8. Rebuild the Arcane template registry from the repository root, after
   `git add`, and commit `arcane-registry.json`:

   ```sh
   python3 .github/scripts/build-arcane-registry.py
   ```

   The script takes the name, description, and category from your row in the
   root `README.md`, and the icon from the `x-arcane` block in `compose.yaml`.
   It leaves out stacks that need files other than `compose.yaml`, `.env`, and
   `README.md`, because Arcane copies only `compose.yaml` and `.env`.

## Update a service

- Read the service README and Compose file before you make changes.
- Preserve the shared network namespace and Tailscale dependency.
- Preserve persistent volumes unless you document a safe migration.
- Use `${VARIABLE}` for Compose interpolation, not `$(VARIABLE)`.
- Update the service README when ports, paths, setup, or behavior change.
- Update the root service list when you add, remove, or rename a service.
- Rebuild `arcane-registry.json`, as in step 8 of "Add a service", and commit
  it when it changed.
- Changing `SERVICE` renames the Tailnet device and its address, the
  containers, and the `./${SERVICE}-data` folder. Treat it like a volume change
  and add an "Upgrading" section.
- Do not rename existing containers or service keys. Other containers and
  `.env` values may refer to them.

Preserve valid service-specific exceptions.

## Remove a service

ScaleTail removes a service when one of these applies:

- Upstream archived the project.
- Upstream has published no new image of the tag that the stack uses for 12
  months. Nightly and development builds do not count.

Only the image of the application counts, not the images of its database or
cache. A tag that the stack pins while upstream publishes newer releases is not
a reason to remove the service: update the pin instead.

1. Delete the directory of the service.
2. Delete its row in the root `README.md`, and update the number of services in
   the `<summary>` line above the table.
3. Add a row to [Removed stacks](documentation/removed-stacks.md), in
   alphabetical order. Link to the last commit on `main` that has the stack,
   and name similar stacks in ScaleTail.
4. Search for the name with `git grep -i`, and remove it from the other files
   that use it, such as `documentation/renamed-stacks.md`,
   `.github/scripts/smoke-test-skip.txt`, and the READMEs of other services.
5. Rebuild `arcane-registry.json`, as in step 8 of "Add a service".

When upstream maintains the project again, the service can come back as a new
service, as described in "Add a service".

## Verify your change

Run the checks that CI runs, from the repository root. Stage new files first,
because the checks see only files that Git knows:

```sh
bash .github/scripts/check.sh
```

It checks the service list, the Compose files, the Tailscale containers, all
Markdown files, and whitespace, and it rebuilds `arcane-registry.json`. Commit
that file when it changed. In a fork, compare with the `main` branch of this
repository: `BASE=upstream/main bash .github/scripts/check.sh`.

The script needs Docker Compose, `jq`, Python 3, and
[uv](https://docs.astral.sh/uv/), which runs the Markdown linter `rumdl`.
Without `uv`, the Markdown check fails. Then download the version that
`.github/workflows/linting.yml` pins from the
[rumdl releases](https://github.com/rvben/rumdl/releases) and run
`rumdl check --config .markdownlint.yml .`.

To check only the Compose files of one stack, run
`bash .github/scripts/check-compose.sh services/my-service`. It gives each
required variable a dummy value, so you do not edit `.env`. These checks do not
prove that the application works.

CI fails when `compose.yaml` turns on Tailscale Funnel, uses an image without a
tag, or changes the image, `TS_USERSPACE`, `TS_AUTH_ONCE`,
`TS_ENABLE_HEALTH_CHECK`, or `TS_BOOT_TIMEOUT` of the Tailscale container, and
when a file contains an auth key.

When possible, start the stack from a copy outside the repository, such as
`cp -R services/my-service /tmp/my-service`, and put real values only in the
copy. A running stack writes `./config`, `./ts/state` (with the Tailscale
device key), and its data folders next to `compose.yaml`. Before you commit,
run `git status` and stage only the files you changed on purpose.

Then confirm:

- Tailscale becomes healthy and joins the Tailnet.
- The application starts and is reachable through the Tailnet.
- The application's main function works.
- Persistent storage and documented LAN access work, when applicable.

## Submit a pull request

Title the pull request `Service: what changes`, such as `Umami: new service`.
For several services, list them or use `All services:`. For other areas, use
`CI:`, `Docs:`, or `Template:`. Fill in the pull request template, and report
the checks you ran and any checks you could not run. Maintainers apply the
labels.
