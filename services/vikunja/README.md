# Vikunja

[Vikunja](https://vikunja.io) is a to-do and project app with lists, boards, and Gantt charts.

This stack runs Vikunja with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                 |
| ------------- | ------------------------------------- |
| Web interface | `https://vikunja.<tailnet>.ts.net`    |
| Service port  | `3456`                                |
| Image         | `vikunja/vikunja`                     |
| Data          | `./vikunja-data/files` (attachments)  |
|               | `./vikunja-data/db` (SQLite database) |

## Before you start

Set these values in `.env`:

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `VIKUNJA_SERVICE_PUBLICURL`. Compose stops with an error if it is empty.
- **`VIKUNJA_SERVICE_SECRET`.** A long random value that signs the login tokens. Generate one with `openssl rand -hex 32`. Compose stops with an error if it is empty.

## Deviations from the standard setup

- **Runs as `root`.** The `application` container runs as user and group `0` through the `user` setting, so that Vikunja can write to the data folders that Docker creates.
- **Public address.** `compose.yaml` builds `VIKUNJA_SERVICE_PUBLICURL` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. Vikunja uses this address for its links, such as in emails, and as the allowed origin of its API.
- **Database.** `VIKUNJA_DATABASE_PATH` in `.env` puts the SQLite database in the mounted `./vikunja-data/db` folder.

## First run

Open the web interface and register the first account.

## Configuration

### Configuration file

This directory contains `config.yml`, a sample configuration file with all settings as comments. To use it, edit the file and uncomment the line that mounts it in the `volumes` block of `compose.yaml`.

## Upgrading

### Address in `.env`

`compose.yaml` now builds `VIKUNJA_SERVICE_PUBLICURL` from `SERVICE` and the new variable `TAILNET_NAME`, and ignores `VIKUNJA_SERVICE_PUBLICURL` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `VIKUNJA_SERVICE_PUBLICURL`.

If your current address is not `https://<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  application:
    environment:
      - VIKUNJA_SERVICE_PUBLICURL=https://vikunja.example.com/
```

### Secret in `.env`

Earlier versions of this stack did not set `VIKUNJA_SERVICE_SECRET`, so Vikunja generated a new secret at every start, which ended every login. The stack now requires the secret in `.env`, and Compose stops with an error until you set it. Add a value with `openssl rand -hex 32`. Existing logins end one last time when you start the stack with the secret. After that, a login stays valid across restarts.

## Links

- [Vikunja documentation](https://vikunja.io/docs)
- [Vikunja source code](https://github.com/go-vikunja/vikunja)
