# Homelable

[Homelable](https://homelable.net/) is a canvas for mapping and documenting your homelab, with network scans and live status checks of each device.

Homelable has no built-in Tailscale support, so this stack runs it with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                                 |
| ------------- | --------------------------------------------------------------------- |
| Web interface | `https://homelable.<tailnet>.ts.net`                                  |
| API           | `https://homelable.<tailnet>.ts.net/api`                              |
| Service port  | `80`                                                                  |
| Images        | `ghcr.io/pouzor/homelable-backend:latest`                             |
|               | `ghcr.io/pouzor/homelable-frontend:latest`                            |
| Data          | `./homelable-data/` (SQLite database, scan settings, and floor plans) |

## Before you start

Set these values in `.env`. Compose stops with an error if one of them is empty.

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `CORS_ORIGINS`.
- **`SECRET_KEY`.** Signs the login sessions. Generate one with `openssl rand -hex 32`. When you change it, everyone has to log in again.
- **`AUTH_PASSWORD_HASH`.** The bcrypt hash of your login password. Generate it with the command below, which asks for the password without showing it. Put the hash in single quotes, as in `AUTH_PASSWORD_HASH='$2b$12$...'`, because Compose would otherwise read the `$` signs as variables.

```sh
docker run --rm -it ghcr.io/pouzor/homelable-backend:latest python -c 'import bcrypt, getpass; print(bcrypt.hashpw(getpass.getpass().encode(), bcrypt.gensalt()).decode())'
```

`AUTH_USERNAME` sets the user name of the login, `admin` by default.

## Deviations from the standard setup

- **Second container.** Homelable consists of a backend and a web front end, as in the [upstream Compose file](https://github.com/Pouzor/homelable/blob/main/docker-compose.prebuilt.yml). The `application` service (`app-homelable`) runs the backend: the API, the network scanner, and the status checks. The `frontend` service (`app-homelable-frontend`) runs nginx, which serves the web interface on port `80` and forwards `/api` to the backend. Both use the network of the `tailscale` container, so `BACKEND_UPSTREAM` points nginx at `127.0.0.1:8000` instead of the Compose service name `backend`. When you change the tag in `IMAGE_URL`, give the frontend image in `compose.yaml` the same tag.
- **Address of the web interface.** The backend accepts the live status connection of the web interface only from an address in `CORS_ORIGINS`. `compose.yaml` builds that address from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. For LAN access, see [Configuration](#configuration).
- **Capability.** The backend gets `NET_RAW` for its ping checks, as in the upstream Compose file.
- **No MAC addresses.** The upstream installation guide puts the backend on the host network, so that scans can read MAC addresses. A container that uses the network of the `tailscale` container cannot do that, so scans find devices by IP address only, as on the upstream default bridge network. A device that gets a new IP address from DHCP then comes back as a new entry.
- **Settings.** `compose.yaml` passes the settings to the backend. The upstream Compose file loads a whole `.env` file instead.
- **No default password.** The upstream `.env.example` sets the login `admin` / `admin`. This stack ships no password hash, so you set your own before the first start.
- **No MCP server.** The upstream Compose file also runs `homelable-mcp`, which gives AI clients access to the canvas. This stack leaves it out, because it is optional and needs two more secrets. See [MCP Server](https://github.com/Pouzor/homelable#mcp-server-ai-integration-optional).

## First run

1. Open the web interface and log in with `AUTH_USERNAME` and the password that you hashed for `AUTH_PASSWORD_HASH`.
2. Set the networks to scan. The default range is `192.168.1.0/24`. Select **Scan Network** in the sidebar to change it and start a scan. Approve the devices that it finds to add them to the canvas.

## Configuration

- **Releases only.** The `latest` tag follows the main branch of Homelable. To stay on releases, use a release tag such as `3.8` for both images: in `IMAGE_URL` and for the frontend image in `compose.yaml`.

- **LAN access.** The optional `ports` block publishes the web interface on port `80` of the Docker host. Add the LAN address to `CORS_ORIGINS` as well, or the live status connection fails there. Put both in a `compose.override.yaml`, as in [Keep your changes in an override file](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file), and keep the Tailnet address in the list:

  ```yaml
  services:
    tailscale:
      ports:
        - 0.0.0.0:80:80
    application:
      environment:
        - 'CORS_ORIGINS=["https://homelable.<tailnet>.ts.net","http://<host-ip>"]'
  ```

- **Integrations.** The Proxmox, Unraid, UniFi, Zigbee2MQTT, and Z-Wave imports, Git sync, the read-only live view, single sign-on with OpenID Connect, and the Homepage widget are set with the variables in the upstream [`.env.example`](https://github.com/Pouzor/homelable/blob/main/.env.example). Add them to the `environment` of the `application` service in a `compose.override.yaml`.

## Links

- [Homelable website](https://homelable.net/)
- [Homelable installation guide](https://github.com/Pouzor/homelable/blob/main/INSTALLATION.md)
- [Homelable settings (`.env.example`)](https://github.com/Pouzor/homelable/blob/main/.env.example)
- [Homelable source code](https://github.com/Pouzor/homelable)
