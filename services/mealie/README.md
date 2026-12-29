# Mealie

[Mealie](https://mealie.io/) is a recipe manager and meal planner, with shopping lists and imports from web addresses.

This stack runs Mealie with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                             |
| ------------- | --------------------------------- |
| Web interface | `https://mealie.<tailnet>.ts.net` |
| Service port  | `9000`                            |
| Image         | `ghcr.io/mealie-recipes/mealie:latest`   |
| Data          | `./mealie-data`                   |

## Before you start

Set this value in `.env`. Compose stops with an error if it is empty.

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `BASE_URL`.

## Deviations from the standard setup

- **Public address.** `compose.yaml` builds `BASE_URL` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. Mealie uses this address for the links in its emails and notifications, and for the login with OpenID Connect.
- **Memory limit.** The stack limits the `application` container to 1000 MB of memory.
- **No sign-up.** `ALLOW_SIGNUP` is `"false"`, so new users need an invitation from an administrator.

## First run

Open the web interface and log in with the default account `changeme@example.com` and password `MyPassword`. Mealie then asks you to set up your own account. Change the email address and the password right away.

## Upgrading

### Address in `.env`

Earlier versions of this stack had a sample address for `BASE_URL` in `compose.yaml`, which you had to replace. The new `compose.yaml` builds `BASE_URL` from `SERVICE` and the new variable `TAILNET_NAME` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `BASE_URL`.

If your current address is not `https://<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  application:
    environment:
      BASE_URL: https://mealie.example.com
```

## Links

- [Mealie documentation](https://docs.mealie.io/)
- [Mealie source code](https://github.com/mealie-recipes/mealie)
