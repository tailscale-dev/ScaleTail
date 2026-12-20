# BitGauge

[BitGauge](https://leinardi.github.io/bitgauge/) is a speed test in the browser that measures the link between a device and a server you run, such as a NAS on the LAN or a homelab that you reach over a VPN. The server stores no results. Each browser keeps its own history.

This stack runs BitGauge with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md). BitGauge has no built-in Tailscale support, and its image contains only the `bitgauge` binary, so the sidecar puts it on your Tailnet. Tailscale Serve takes the place of the reverse proxy in the upstream examples and adds HTTPS and HTTP/2.

## At a glance

| Item          | Value                               |
| ------------- | ----------------------------------- |
| Web interface | `https://bitgauge.<tailnet>.ts.net` |
| Service port  | `8080`                              |
| Image         | `ghcr.io/leinardi/bitgauge:0`       |
| Data          | None                                |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

- **No data folder.** BitGauge writes no files and keeps no results on the server, so the stack has no volumes.
- **Trusted proxy.** Tailscale Serve connects to BitGauge from `127.0.0.1` and sends the address of the Tailnet device in the `X-Forwarded-For` header. `BITGAUGE_SERVER__TRUSTED_PROXIES=127.0.0.1/32` makes BitGauge use that address. Without it, every device shows up as `127.0.0.1`, and all devices share one set of rate limits, such as 8 parallel streams. BitGauge ignores the header on requests to the LAN port, because they do not come from `127.0.0.1`.
- **Hardening from upstream.** As in the upstream `compose.yaml`, the `application` container has a read-only root filesystem, drops every capability, and sets `no-new-privileges`.
- **No `TZ`.** BitGauge logs in UTC and reads no time zone, so the stack does not pass `TZ` to it.

## First run

Nothing to set up. Open the web interface.

Use a browser on the device whose link you want to measure, and select **Start test**.

## Configuration

- **What the test measures.** Through Tailscale Serve, the test measures the path from the device to this stack over your Tailnet: a direct connection or a DERP relay, plus the Serve proxy in the `tailscale` container. To measure your local network without Tailscale, uncomment the `ports` block in `compose.yaml` and open `http://<docker-host>:8080`. That port serves plain HTTP.
- **Settings.** Every setting is a `BITGAUGE_` variable, with `__` between the levels, such as `BITGAUGE_SERVER__DISPLAY_NAME=Home` for the name in the web interface. Add them under `environment` of the `application` service, and apply them with `docker compose up -d`. BitGauge does not start when a setting is unknown or not valid, and `docker compose logs application` names the setting. The [configuration reference](https://leinardi.github.io/bitgauge/features/configuration/) lists every setting.
- **Metrics.** `BITGAUGE_METRICS__ENABLED=true` serves Prometheus metrics at `/metrics`. The endpoint has no authentication, and Tailscale Serve forwards every path, so every Tailnet device that may reach this one can read it.

## Links

- [BitGauge documentation](https://leinardi.github.io/bitgauge/)
- [Getting started](https://leinardi.github.io/bitgauge/getting-started/), [configuration](https://leinardi.github.io/bitgauge/features/configuration/), and [deployment behind a reverse proxy](https://leinardi.github.io/bitgauge/features/deployment-example/)
- [BitGauge source code](https://github.com/leinardi/bitgauge)
