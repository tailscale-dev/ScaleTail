# Homepage

[Homepage](https://gethomepage.dev/) is a dashboard that you set up in YAML, with bookmarks and live data from applications and Docker.

This stack runs Homepage with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                               |
| ------------- | ----------------------------------- |
| Web interface | `https://homepage.<tailnet>.ts.net` |
| Service port  | `3000`                              |
| Image         | `ghcr.io/gethomepage/homepage`      |
| Data          | `./homepage-data/config`            |

## Before you start

Set this value in `.env`. Compose stops with an error if it is empty.

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the host name `<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `HOMEPAGE_ALLOWED_HOSTS`.

## Deviations from the standard setup

- **Allowed host.** Homepage only answers requests for the host names in `HOMEPAGE_ALLOWED_HOSTS`. `compose.yaml` builds this value from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device.
- **Docker socket.** Homepage mounts `/var/run/docker.sock` read-only for its Docker integration. Remove the line if you do not use it. The `:ro` flag only makes the socket file read-only. It does not limit what the service can do through the Docker API, so treat access to the socket as root access to the Docker host.

## First run

Homepage has no login. Open the web interface, then edit the YAML files in `./homepage-data/config` to add your services, bookmarks, and widgets.

## Upgrading

### Host name in `.env`

Compose now stops with an error while `TAILNET_NAME` in `.env` is empty. Set it to your Tailnet name, without `.ts.net`.

`compose.yaml` now builds `HOMEPAGE_ALLOWED_HOSTS` from `SERVICE` too, instead of the fixed name `homepage`. If you use another `SERVICE`, you no longer need to change this line.

## Links

- [Homepage documentation](https://gethomepage.dev/configs/)
- [Homepage source code](https://github.com/gethomepage/homepage)
