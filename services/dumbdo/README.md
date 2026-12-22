# DumbDo

[DumbDo](https://github.com/DumbWareio/DumbDo) is a to-do list with no accounts or database, stored in one file.

> [!WARNING]
> DumbDo has had no upstream commit and no new image since December 2025. The image that this stack runs gets no security fixes, so it becomes more vulnerable over time as new flaws are found. Run it only on your tailnet, do not enable Tailscale Funnel for it, and move to a maintained alternative when you can.

This stack runs DumbDo with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                             |
| ------------- | --------------------------------- |
| Web interface | `https://dumbdo.<tailnet>.ts.net` |
| Service port  | `3000`                            |
| Image         | `dumbwareio/dumbdo`               |
| Data          | `./dumbdo-data`                   |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

None.

## First run

Nothing to set up. Open the web interface. DumbDo has no login by default, so everyone who can reach the device on your Tailnet can edit the lists.

## Links

- [DumbDo documentation and source code](https://github.com/DumbWareio/DumbDo)
