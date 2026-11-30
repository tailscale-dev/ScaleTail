# Stirling PDF

[Stirling PDF](https://github.com/Stirling-Tools/Stirling-PDF) is a PDF toolbox that runs on the server. The free plan includes the tools for up to five users.

This stack runs Stirling PDF with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                                    |
| ------------- | ------------------------------------------------------------------------ |
| Web interface | `https://stirling-pdf.<tailnet>.ts.net`                                  |
| Service port  | `8080`                                                                   |
| Image         | `frooodle/s-pdf:latest`                                                  |
| Data          | `./stirling-pdf-data/extraConfigs` (settings and database)               |
|               | `./stirling-pdf-data/trainingData` (language files for text recognition) |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

None.

## First run

Open the web interface and log in with username `admin` and password `stirling`. Stirling PDF creates this account at the first start, so change the password right after you log in.

## Upgrading

This stack moved from `services/stirlingpdf` to `services/stirling-pdf`, and the default `SERVICE` changed from `stirlingpdf` to `stirling-pdf`. To keep your device, its address, and your data, keep `SERVICE=stirlingpdf` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [Stirling PDF documentation](https://docs.stirlingpdf.com/)
- [Stirling PDF source code](https://github.com/Stirling-Tools/Stirling-PDF)
