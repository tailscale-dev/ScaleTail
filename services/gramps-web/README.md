# Gramps Web

[Gramps Web](https://www.grampsweb.org/) is a genealogy web app for browsing and editing a family tree together.

This stack runs Gramps Web with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                                                                              |
| ------------- | ------------------------------------------------------------------------------------------------------------------ |
| Web interface | `https://gramps-web.<tailnet>.ts.net`                                                                              |
| Service port  | `5000`                                                                                                             |
| Images        | `ghcr.io/gramps-project/grampsweb:latest`                                                                          |
|               | `docker.io/library/redis:7.2.4-alpine`                                                                             |
| Data          | `./gramps-web-data/gramps_db` (family tree database)                                                               |
|               | `./gramps-web-data/gramps_media` (media files)                                                                     |
|               | `./gramps-web-data/gramps_users` (user database)                                                                   |
|               | `./gramps-web-data/gramps_secret` (secret key)                                                                     |
|               | `./gramps-web-data/gramps_index`, `gramps_thumb_cache`, `gramps_cache`, and `gramps_tmp` (search index and caches) |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

- **Extra containers.** The stack runs `grampsweb_celery`, a worker for background tasks that uses the same image and the same data folders, and `grampsweb_redis`. The worker uses the network of the `tailscale` container, like Gramps Web itself. Redis uses the default Compose network, and Gramps Web reaches it by its service name through Docker's DNS. Keep `TS_ACCEPT_DNS` disabled, because MagicDNS cannot resolve that name.
- **Tree name.** `GRAMPSWEB_TREE` in `compose.yaml` sets the name of the family tree to `Gramps Web`.

## First run

Open the web interface. Gramps Web asks you to create the owner account. Then start an empty tree or import a Gramps XML file.

## Upgrading

This stack moved from `services/grampsweb` to `services/gramps-web`, and the default `SERVICE` changed from `grampsweb` to `gramps-web`. To keep your device, its address, and your data, keep `SERVICE=grampsweb` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [Gramps Web documentation](https://www.grampsweb.org/)
- [Gramps Web source code](https://github.com/gramps-project/gramps-web)
