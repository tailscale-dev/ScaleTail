# Eigenfocus

[Eigenfocus](https://eigenfocus.com/) is a project and task manager with boards, time tracking, and focus tools.

This stack runs Eigenfocus with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                             |
| ------------- | ------------------------------------------------- |
| Web interface | `https://eigenfocus.<tailnet>.ts.net`             |
| Service port  | `3000`                                            |
| Image         | `eigenfocus/eigenfocus:1.6.0-free`                |
| Data          | `./eigenfocus-data` (database and uploaded files) |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

- **Pinned version.** `IMAGE_URL` in `.env` pins Eigenfocus to version `1.6.0-free`, the free edition. Upstream publishes no `latest` tag for it.

## First run

Open the web interface. Eigenfocus sends you to the profile page, where you enter your name and preferences before you create the first project.

## Upgrading

Earlier versions of this stack pinned Eigenfocus `0.8.0`. The stack now pins `1.6.0-free`, which changes the database at the first start. Copy the data folder first, because `0.8.0` cannot read the new database:

```bash
docker compose down
sudo cp -a eigenfocus-data eigenfocus-data-backup
docker compose pull && docker compose up -d
```

## Links

- [Eigenfocus website](https://eigenfocus.com/)
- [Eigenfocus source code](https://github.com/Eigenfocus/eigenfocus)
