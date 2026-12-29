# Slink

[Slink](https://github.com/andrii-kryvoviaz/slink) is an image hosting platform that shares uploads through links.

This stack runs Slink with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                      |
| ------------- | ------------------------------------------ |
| Web interface | `https://slink.<tailnet>.ts.net`           |
| Service port  | `3000`                                     |
| Image         | `anirdev/slink:latest`                            |
| Data          | `./slink-data/var/data` (application data) |
|               | `./slink-data/images` (uploaded images)    |

## Before you start

Set `TAILNET_NAME` in `.env`. Your Tailnet name is the part between the service name and `.ts.net`, for example `tail1234`. Compose stops with an error if it is empty.

## Deviations from the standard setup

- **Public address.** `compose.yaml` builds `ORIGIN` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. Slink needs the correct address for its cookies.

## First run

1. Open `https://slink.<tailnet>.ts.net/profile/signup` and create your account.

2. The stack sets `USER_APPROVAL_REQUIRED=true`, so a new account must be activated first:

   ```bash
   docker exec -it app-slink slink user:activate --email=<user-email>
   ```

3. Make your account an administrator:

   ```bash
   docker exec -it app-slink slink user:grant:role --email=<user-email> ROLE_ADMIN
   ```

## Upgrading

Earlier versions of this stack had the address of Slink in `compose.yaml`. `compose.yaml` now builds `ORIGIN` from `SERVICE` and the new variable `TAILNET_NAME` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `ORIGIN`.

## Links

- [Slink documentation](https://docs.slinkapp.io/)
- [Slink source code](https://github.com/andrii-kryvoviaz/slink)
