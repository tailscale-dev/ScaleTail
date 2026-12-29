# KitchenOwl

[KitchenOwl](https://kitchenowl.org/) is a grocery list and recipe manager for households, with meal planning and expenses.

This stack runs KitchenOwl with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                 |
| ------------- | ------------------------------------- |
| Web interface | `https://kitchenowl.<tailnet>.ts.net` |
| Service port  | `8080`                                |
| Image         | `tombursch/kitchenowl`                |
| Data          | `./kitchenowl-data`                   |

## Before you start

Set these values in `.env`. Compose stops with an error if one of them is empty.

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `FRONT_URL`.
- **`JWT_SECRET_KEY`.** A long random value that signs the login tokens. Generate one with `openssl rand -hex 32`.

## Deviations from the standard setup

- **Service name.** The application service is called `kitchenowl`, not `application`.
- **Public address.** `compose.yaml` builds `FRONT_URL` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. KitchenOwl uses this address for its links, such as in emails, and for the login with OpenID Connect.
- **The container reads the whole `.env` file.** The `kitchenowl` container loads `.env` through `env_file`. Every variable in that file is therefore present in its environment, except `TS_AUTHKEY`. `compose.yaml` sets it to an empty value for it, because only the `tailscale` container uses the auth key.

## First run

Open the web interface and create the first account, which becomes the administrator. Then create your household and invite the other members.

In the KitchenOwl apps, use `https://kitchenowl.<tailnet>.ts.net` as the server address. The device must be connected to your Tailnet.

## Configuration

### OpenID Connect

KitchenOwl can use an OpenID Connect provider for the login, such as Authentik, Authelia, Keycloak, or [Pocket ID](../pocket-id/).

1. In `.env`, uncomment and fill in `OIDC_ISSUER`, `OIDC_CLIENT_ID`, and `OIDC_CLIENT_SECRET`.
2. Uncomment the matching lines in the `environment` block of `compose.yaml`.

See the [KitchenOwl OpenID Connect documentation](https://docs.kitchenowl.org/latest/self-hosting/oidc/).

## Upgrading

### Address in `.env`

`compose.yaml` now builds `FRONT_URL` from `SERVICE` and the new variable `TAILNET_NAME`, and ignores `FRONT_URL` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `FRONT_URL`, or from the address that you open in the browser if you never set it.

If your current address is not `https://<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  kitchenowl:
    environment:
      - FRONT_URL=https://kitchenowl.example.com
```

## Links

- [KitchenOwl documentation](https://docs.kitchenowl.org/)
- [KitchenOwl source code](https://github.com/TomBursch/kitchenowl)
