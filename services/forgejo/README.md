# Forgejo

[Forgejo](https://forgejo.org/) is a community-governed Git forge, forked from Gitea.

This stack runs Forgejo with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                             |
| ------------- | ----------------------------------------------------------------- |
| Web interface | `https://forgejo.<tailnet>.ts.net`                                |
| Service port  | `3000`                                                            |
| Git over SSH  | Port `22` on the Tailscale IP address of `forgejo`                |
| Image         | `codeberg.org/forgejo/forgejo:15`                                 |
| Data          | `./forgejo-data/data` (repositories, database, and configuration) |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

- **Git over SSH.** The SSH server of Forgejo listens on port `22` of the Tailscale IP address of the device. It does not use Tailscale Serve.
- **Time zone.** The stack mounts `/etc/timezone` and `/etc/localtime` of the Docker host read-only, in addition to `TZ`.
- **User and group.** The image uses `USER_UID` and `USER_GID` for the owner of the data, which `compose.yaml` sets to `1000`.

## First run

Open the web interface. Forgejo shows its installation page:

1. Keep SQLite as the database, or enter the details of your own database.
2. Set the server domain to `forgejo.<tailnet>.ts.net` and the base URL to `https://forgejo.<tailnet>.ts.net/`.
3. Create the administrator account at the bottom of the page. If you skip this, the first account that registers becomes the administrator.

## Upgrading

Earlier versions of this stack ran Forgejo 12, which gets no more security fixes. The stack now runs Forgejo 15, the long-term support release, which gets fixes until July 2027. Forgejo changes its database at the first start, and Forgejo 12 cannot read it afterwards. Read the [release notes](https://forgejo.org/docs/latest/admin/upgrade/) for changes that affect you, and copy the data folder first:

```bash
docker compose down
sudo cp -a forgejo-data forgejo-data-backup
docker compose pull && docker compose up -d
```

## Links

- [Forgejo documentation](https://forgejo.org/docs/latest/)
- [Forgejo source code](https://codeberg.org/forgejo/forgejo)
- [Video: a private Git server with Tailscale and Forgejo](https://www.youtube.com/watch?v=JcrcbkDGJuk)
