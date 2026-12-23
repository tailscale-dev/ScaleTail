# AFFiNE

[AFFiNE](https://affine.pro/) is a workspace for documents, whiteboards, and databases.

This stack runs AFFiNE with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                               |
| ------------- | ----------------------------------- |
| Web interface | `https://affine.<tailnet>.ts.net`   |
| Service port  | `3010`                              |
| Images        | `ghcr.io/toeverything/affine`       |
|               | `pgvector/pgvector:pg16`            |
|               | `redis:8`                           |
| Data          | `./affine-storage` (uploaded files) |
|               | `./affine-config` (configuration)   |
|               | `./postgres` (PostgreSQL database)  |

## Before you start

Set these values in `.env`:

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `AFFINE_SERVER_EXTERNAL_URL`. Compose stops with an error if it is empty.
- **`DB_PASSWORD`.** The password of the database. Use letters and digits only, because the database address contains it. It is empty, and Compose stops with an error until you set it.

## Deviations from the standard setup

- **Extra containers.** The stack runs `postgres`, `redis`, and `affine_migration`. The migration container prepares the database and then exits. All three use the default Compose network, and AFFiNE reaches them by their service name through Docker's DNS. Keep `TS_ACCEPT_DNS` disabled, because MagicDNS cannot resolve these names.
- **Public address.** `compose.yaml` builds `AFFINE_SERVER_EXTERNAL_URL` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. AFFiNE uses this address for its links and redirects.
- **Image version.** `AFFINE_REVISION` in `.env` selects the version of the AFFiNE image.
- **Data folders.** The data is in `./affine-storage`, `./affine-config`, and `./postgres`, not in a `./affine-data` folder.
- **The containers read the whole `.env` file.** The `application` and `affine_migration` containers load `.env` through `env_file`. Every variable in that file is therefore present in their environment, except `TS_AUTHKEY`. `compose.yaml` sets it to an empty value for them, because only the `tailscale` container uses the auth key.

## First run

Open the web interface. AFFiNE sends you to its setup page, where you create the administrator account.

## Upgrading

### Address in `.env`

`compose.yaml` now builds `AFFINE_SERVER_EXTERNAL_URL` from `SERVICE` and the new variable `TAILNET_NAME`, and ignores `AFFINE_SERVER_EXTERNAL_URL` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `AFFINE_SERVER_EXTERNAL_URL`. If you used `AFFINE_SERVER_HOST` and `AFFINE_SERVER_HTTPS` instead, delete them. `AFFINE_SERVER_EXTERNAL_URL` takes precedence.

If your current address is not `https://<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  application:
    environment:
      - AFFINE_SERVER_EXTERNAL_URL=https://affine.example.com
```

### Database password

Earlier versions of this stack had a sample value for `DB_PASSWORD` in `.env`. It is now empty, and Compose stops with an error until you set it. If you already run the stack, keep the values that you use now. This is required for the database password, because the database applies it only at the first start. If you kept the sample value, set `DB_PASSWORD=affine` again. The database still uses it.

## Links

- [AFFiNE self-hosting documentation](https://docs.affine.pro/self-host-affine)
- [AFFiNE source code](https://github.com/toeverything/affine)
