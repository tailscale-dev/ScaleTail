# IT-Tools

[IT-Tools](https://github.com/CorentinTh/it-tools) is a collection of online tools for developers and IT staff.

> [!WARNING]
> IT-Tools has had no new release since October 2024. The image that this stack runs gets no security fixes, so it becomes more vulnerable over time as new flaws are found. Run it only on your tailnet, do not enable Tailscale Funnel for it, and move to a maintained alternative when you can.

This stack runs IT-Tools with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                               |
| ------------- | ----------------------------------- |
| Web interface | `https://it-tools.<tailnet>.ts.net` |
| Service port  | `80`                                |
| Image         | `corentinth/it-tools:latest`               |
| Data          | None                                |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

- **No data folder.** IT-Tools runs in your browser and stores nothing on the server, so the stack has no volumes.

## First run

Nothing to set up. Open the web interface.

## Links

- [IT-Tools source code](https://github.com/CorentinTh/it-tools)
