# Kaneo

[Kaneo](https://kaneo.app/) is a project tracker with boards and tasks, an alternative to Trello and Linear.

This stack runs Kaneo with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                              |
| ------------- | -------------------------------------------------- |
| Web interface | `https://kaneo.<tailnet>.ts.net`                   |
| Service port  | `5173`                                             |
| Images        | `ghcr.io/usekaneo/kaneo`                           |
|               | `postgres:16-alpine`                               |
| Data          | `./kaneo-data/postgres_data` (PostgreSQL database) |

## Before you start

Set these values in `.env`. Compose stops with an error if one of them is empty:

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `KANEO_CLIENT_URL`.
- **`AUTH_SECRET` and `DB_PASSWORD`.** Two different random values. Generate each with `openssl rand -hex 32`.

## Deviations from the standard setup

- **Extra container.** The stack runs a `postgres` container. It uses the network of the `tailscale` container as well, so Kaneo reaches it at `localhost`. PostgreSQL listens only on the loopback address of the device, so other devices on your Tailnet cannot reach it.
- **Public address.** `KANEO_CLIENT_URL` is built from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. Kaneo derives the address of its API from it.
- **Database image.** `IMAGE_URL_DATABASE` in `.env` selects the PostgreSQL image.
- **The containers read the whole `.env` file.** Both containers load `.env` through `env_file`. Every variable in that file is therefore present in their environment, except `TS_AUTHKEY`. `compose.yaml` sets it to an empty value for them, because only the `tailscale` container uses the auth key.

## First run

Open the web interface and sign up to create the first account. Then create your workspace.

## Upgrading

### Address in `.env`

`compose.yaml` now builds `KANEO_CLIENT_URL` from `SERVICE` and the new variable `TAILNET_NAME`, and ignores a `KANEO_CLIENT_URL` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `KANEO_CLIENT_URL`. If you use another address, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  application:
    environment:
      KANEO_CLIENT_URL: https://kaneo.example.com
```

### Single image

Since [release v2.7.0](https://github.com/usekaneo/kaneo/releases/tag/v2.7.0), Kaneo is a single image. Earlier versions of this stack ran a `frontend` and a `backend` container. See [Upgrade Kaneo](https://kaneo.app/docs/core/operations/upgrades) in the upstream documentation.

When you update from such a version, start the stack with `docker compose up -d --remove-orphans`. Compose then removes the old `frontend` and `backend` containers, which use the same ports as the new container.

### Database on localhost

Earlier versions listened on all addresses of the device, so PostgreSQL was reachable from your Tailnet. This version makes it listen on localhost only. Your data stays in place. Run `docker compose up -d` to recreate the `postgres` container. Any tool that connects to the database from another device stops working.

## Links

- [Kaneo documentation](https://kaneo.app/docs)
- [Kaneo Docker Compose installation](https://kaneo.app/docs/core/installation/docker-compose)
- [Kaneo source code](https://github.com/usekaneo/kaneo)
