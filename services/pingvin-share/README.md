# Pingvin Share

[Pingvin Share](https://github.com/stonith404/pingvin-share) is a file sharing platform with links that can expire.

> [!WARNING]
> Upstream archived Pingvin Share on June 29, 2025. Its author points to the maintained fork Pingvin Share X. The image that this stack runs gets no security fixes, so it becomes more vulnerable over time as new flaws are found. Run it only on your tailnet, do not enable Tailscale Funnel for it, and move to a maintained alternative when you can.

This stack runs Pingvin Share with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                     |
| ------------- | --------------------------------------------------------- |
| Web interface | `https://pingvin-share.<tailnet>.ts.net`                  |
| Service port  | `3000`                                                    |
| Image         | `stonith404/pingvin-share:latest`                                |
| Data          | `./pingvin-share-data/data` (database and uploaded files) |
|               | `./pingvin-share-data/images` (logo and icons)            |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

None.

## First run

Open the web interface and sign up. The first account becomes the administrator. Registration stays open for everyone who can reach the device on your Tailnet, until you disable it in the administration settings.

## Links

- [Pingvin Share source code](https://github.com/stonith404/pingvin-share)
