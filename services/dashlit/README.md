# DashLit

[DashLit](https://codewec.github.io/dashlit/) is a start page for your links and services, with several dashboards, user accounts, and status checks for each link.

DashLit has no built-in Tailscale support, so this stack runs it with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                  |
| ------------- | ------------------------------------------------------ |
| Web interface | `https://dashlit.<tailnet>.ts.net`                     |
| Service port  | `8080`                                                 |
| Image         | `ghcr.io/codewec/dashlit:latest`                       |
| Data          | `./dashlit-data/` (SQLite database and uploaded icons) |

## Before you start

1. Create the data folder yourself and make user `10001` its owner. Docker creates missing folders as user `root`. The image runs DashLit as user `10001`, which cannot write to a folder that `root` owns. DashLit then logs `STORAGE PERMISSION ERROR`, answers every request with an error page, and the container becomes unhealthy.

   ```bash
   mkdir -p dashlit-data
   sudo chown 10001:10001 dashlit-data
   ```

   If you fix the owner after the first start, restart DashLit with `docker compose restart application`.

2. Set `JWT_SECRET` in `.env`. It signs the login sessions. Generate it with `openssl rand -hex 32`. Compose stops with an error if it is empty, because DashLit 1.1.3 would otherwise sign the sessions with a default value that is public. When you change it, everyone has to log in again.

## Deviations from the standard setup

- **Data folder.** The upstream Compose file stores `/data` in a named volume, which Docker creates with the owner from the image. This stack keeps the data in `./dashlit-data`, as the other stacks do, so you set its owner yourself (see [Before you start](#before-you-start)).
- **Settings.** `compose.yaml` passes only `JWT_SECRET` and `TZ`. The upstream Compose file also passes the login and OIDC settings, empty or at their defaults. See [Configuration](#configuration) to set them.

## First run

Open the web interface and register an account. The first account becomes the administrator.

Registration stays open after that: anyone who can reach the device on your Tailnet can register a regular account. To close it, see [Configuration](#configuration).

## Configuration

DashLit reads its settings from environment variables, listed in the [configuration guide](https://codewec.github.io/dashlit/guide/configuration). Add them to the `application` service in a `compose.override.yaml`, as in [Keep your changes in an override file](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file). For example, to stop new password registrations:

```yaml
services:
  application:
    environment:
      - DISABLE_PASSWORD_REGISTRATION=true
```

For single sign-on with OpenID Connect, add the `OIDC_` variables from the [OIDC guide](https://codewec.github.io/dashlit/guide/oidc) in the same way. Set `OIDC_REDIRECT_URL` to `https://dashlit.<tailnet>.ts.net/api/auth/oidc/callback`, and register the same URL with your identity provider.

## Links

- [DashLit documentation](https://codewec.github.io/dashlit/)
- [DashLit installation guide](https://codewec.github.io/dashlit/guide/installation)
- [DashLit source code](https://github.com/codewec/dashlit)
