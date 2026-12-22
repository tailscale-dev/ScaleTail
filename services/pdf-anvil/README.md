# PDF Anvil

[PDF Anvil](https://github.com/Ahmad-Alkaf/pdf-anvil) is a PDF toolbox that runs in your browser. Files are processed on your device and are not uploaded.

This stack runs PDF Anvil with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                  |
| ------------- | -------------------------------------- |
| Web interface | `https://pdf-anvil.<tailnet>.ts.net`   |
| Service port  | `80`                                   |
| Image         | `ghcr.io/ahmad-alkaf/pdf-anvil:latest` |
| Data          | None                                   |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

- **No data folder.** PDF Anvil runs in your browser and stores nothing on the server, so the stack has no volumes.

## First run

Nothing to set up. Open the web interface.

## Links

- [PDF Anvil self-hosting guide](https://github.com/Ahmad-Alkaf/pdf-anvil#self-host)
- [PDF Anvil source code](https://github.com/Ahmad-Alkaf/pdf-anvil)
