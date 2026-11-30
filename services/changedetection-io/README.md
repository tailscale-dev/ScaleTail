# changedetection.io

[changedetection.io](https://github.com/dgtlmoon/changedetection.io) watches web pages and notifies you when their content changes.

This stack runs changedetection.io with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                         |
| ------------- | --------------------------------------------- |
| Web interface | `https://changedetection-io.<tailnet>.ts.net` |
| Service port  | `5000`                                        |
| Image         | `ghcr.io/dgtlmoon/changedetection.io:latest`  |
| Data          | `./changedetection-io-data/datastore`         |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

None.

## First run

changedetection.io has no password by default. Open the web interface and add the first page to watch. To require a password, set one under **Settings**.

## Upgrading

This stack moved from `services/changedetection` to `services/changedetection-io`, and the default `SERVICE` changed from `changedetection` to `changedetection-io`. To keep your device, its address, and your data, keep `SERVICE=changedetection` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [changedetection.io documentation](https://github.com/dgtlmoon/changedetection.io/wiki)
- [changedetection.io source code](https://github.com/dgtlmoon/changedetection.io)
