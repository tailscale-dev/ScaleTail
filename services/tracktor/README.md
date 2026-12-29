# Tracktor

[Tracktor](https://github.com/javedh-dev/tracktor) tracks vehicle fuel, maintenance, insurance, and documents.

Tracktor is under active development and can have breaking changes. Back up your data before you update.

This stack runs Tracktor with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                               |
| ------------- | ----------------------------------- |
| Web interface | `https://tracktor.<tailnet>.ts.net` |
| Service port  | `3000`                              |
| Image         | `ghcr.io/javedh-dev/tracktor`       |
| Data          | `./tracktor-data`                   |

## Before you start

Set this value in `.env`. Compose stops with an error if it is empty.

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `CORS_ORIGINS`.

## Deviations from the standard setup

- **Allowed origin.** `compose.yaml` builds `CORS_ORIGINS` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. In a browser, only pages from this address can read the answers of the Tracktor API.
- **Service port.** Tracktor listens on port `3000`. `SERVICEPORT` in `.env` is only the host port of the optional `ports` block.

## First run

Open the web interface. Tracktor sends you to the registration page, where you create the first account.

## Upgrading

### Address in `.env`

`TAILNET_NAME` in `.env` replaces `TS_TAILNET`. Compose stops with an error until you set it. Use the value of your current `TS_TAILNET`, and delete that line.

## Links

- [Tracktor documentation and source code](https://github.com/javedh-dev/tracktor)
