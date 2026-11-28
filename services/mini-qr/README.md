# Mini QR

[Mini QR](https://github.com/lyqht/mini-qr) creates, styles, and scans QR codes in the browser.

This stack runs Mini QR with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                              |
| ------------- | ---------------------------------- |
| Web interface | `https://mini-qr.<tailnet>.ts.net` |
| Service port  | `8080`                             |
| Image         | `ghcr.io/lyqht/mini-qr`            |
| Data          | None                               |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

- **No data folder.** Mini QR runs in your browser and stores nothing on the server, so the stack has no application data.

## First run

Nothing to set up. Open the web interface.

## Upgrading

This stack moved from `services/miniqr` to `services/mini-qr`. `SERVICE` stays `mini-qr`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [Mini QR documentation and source code](https://github.com/lyqht/mini-qr)
