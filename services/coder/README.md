# Coder

[Coder](https://coder.com/) provisions development environments and AI coding agents from Terraform templates.

This stack runs Coder with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                           |
| ------------- | ----------------------------------------------- |
| Web interface | `https://coder.<tailnet>.ts.net`                |
| Service port  | `7080`                                          |
| Images        | `ghcr.io/coder/coder`                           |
|               | `postgres:17`                                   |
| Data          | `./coder-data/coder-home` (Coder home folder)   |
|               | `./coder-data/coder-data` (PostgreSQL database) |

## Before you start

1. Create the home folder yourself and make user `1000` its owner. Docker creates missing folders as user `root`. The Coder image runs as user and group `1000` and then fails with `mkdir /home/coder/.cache: permission denied`.

   ```bash
   mkdir -p coder-data/coder-home
   sudo chown 1000:1000 coder-data/coder-home
   ```

2. Set these values in `.env`:

   - **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `CODER_ACCESS_URL`. Compose stops with an error if it is empty.
   - **`POSTGRES_PASSWORD`.** The password of the database. Use letters and digits only, because the database address contains it. Compose stops with an error if it is empty.

## Deviations from the standard setup

- **Extra container.** The stack runs a `database` container with PostgreSQL. It uses the network of the `tailscale` container as well, so Coder reaches it at `localhost`. PostgreSQL listens only on the loopback address of the device, so other devices on your Tailnet cannot reach it.
- **Docker socket.** Coder mounts `/var/run/docker.sock` read-only, so that templates can use Docker on the host. The `:ro` flag only makes the socket file read-only. It does not limit what the service can do through the Docker API, so treat access to the socket as root access to the Docker host.
- **Public address.** `compose.yaml` builds `CODER_ACCESS_URL` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. Users and workspaces connect to Coder at this address.
- **Image version.** `CODER_VERSION` in `.env` selects the version of the Coder image.

## First run

Open the web interface and create the first account, which becomes the administrator.

## Upgrading

### Address in `.env`

`compose.yaml` now builds `CODER_ACCESS_URL` from `SERVICE` and the new variable `TAILNET_NAME`, and ignores `CODER_ACCESS_URL` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `CODER_ACCESS_URL`.

If your current address is not `https://<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  application:
    environment:
      CODER_ACCESS_URL: "https://coder.example.com"
```

### Database password

Earlier versions of this stack had a sample value for `POSTGRES_PASSWORD` in `.env`. It is now empty, and Compose stops with an error until you set it. If you already run the stack, keep the values that you use now. This is required for the database password, because the database applies it only at the first start. If you kept the sample value, set `POSTGRES_PASSWORD=strongpassword` again. The database still uses it.

### Database listens on localhost

Earlier versions listened on all addresses of the device, so PostgreSQL was reachable from your Tailnet. This version makes it listen on localhost only. Your data stays in place. Run `docker compose up -d` to recreate the `database` container. Any tool that connects to the database from another device stops working.

## Links

- [Coder documentation](https://coder.com/docs)
- [Coder source code](https://github.com/coder/coder)
