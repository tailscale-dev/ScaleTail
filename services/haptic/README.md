# Haptic

[Haptic](https://github.com/chroxify/haptic) is a Markdown editor that keeps notes in the browser, not on the server.

> [!WARNING]
> Haptic has had no upstream commit since October 2025, and its image has had no update since September 2024. The image that this stack runs gets no security fixes, so it becomes more vulnerable over time as new flaws are found. Run it only on your tailnet, do not enable Tailscale Funnel for it, and move to a maintained alternative when you can.

This stack runs Haptic with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                             |
| ------------- | --------------------------------- |
| Web interface | `https://haptic.<tailnet>.ts.net` |
| Service port  | `80`                              |
| Image         | `chroxify/haptic-web`             |
| Data          | None                              |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

- **No data folder.** The stack has no volumes. Haptic stores your notes in the browser of each device, not on the server.

## First run

Nothing to set up. Open the web interface.

## Links

- [Haptic documentation and source code](https://github.com/chroxify/haptic)
