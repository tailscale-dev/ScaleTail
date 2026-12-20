# RunWisp

[RunWisp](https://runwisp.com/) is a cron daemon and process supervisor in one binary. It runs the tasks and services you define in `runwisp.toml` and shows the output, exit code, and duration of every run in its web interface.

This stack runs RunWisp with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                |
| ------------- | ---------------------------------------------------- |
| Web interface | `https://runwisp.<tailnet>.ts.net`                   |
| Service port  | `9477`                                               |
| Image         | `runwisp/runwisp:1`                                  |
| Data          | `./runwisp-data/config/` (`runwisp.toml`)            |
|               | `./runwisp-data/data/` (SQLite database, run output) |

## Before you start

- **Config folder.** Run `mkdir -p runwisp-data/config` before the first start. Otherwise Docker creates the folder as `root`, and you need `sudo` to edit `runwisp.toml`.
- **Password.** Set `RUNWISP_PASSWORD` in `.env`. It is the password for the web interface. Generate one with `openssl rand -hex 24`. Compose stops with an error until it is set.

## Deviations from the standard setup

None.

## First run

1. Open the web interface and sign in with the password from `.env`.

2. At the first start, RunWisp writes a starter config with one example task to `./runwisp-data/config/runwisp.toml`. Add your tasks there, then apply the change:

   ```bash
   docker exec app-runwisp runwisp reload
   ```

## Configuration

- **Tools for your tasks.** A task runs with `/bin/sh -c` inside the RunWisp container, which has `bash`, `tzdata`, and `ca-certificates` and little else. To run tasks in other containers, use the `runwisp/runwisp:1-docker` image and mount `/var/run/docker.sock`. Every task then has root-level access to the Docker host. See [Where tasks run](https://docs.runwisp.com/getting-started/docker/#where-tasks-run).
- **Other Tailnet devices.** A task reaches other Tailnet devices by their Tailscale IP address. To use MagicDNS names instead, see the [DNS section of the standard setup](../../documentation/standard-setup.md#dns).

## Links

- [RunWisp documentation](https://docs.runwisp.com/)
- [RunWisp Docker instructions](https://docs.runwisp.com/getting-started/docker/)
- [RunWisp source code](https://github.com/runwisp/runwisp)
