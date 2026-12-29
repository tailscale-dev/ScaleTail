# Karakeep

[Karakeep](https://karakeep.app/) is a bookmark manager that archives links, notes, and images, with full-text search and AI tagging.

This stack runs Karakeep with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                    |
| ------------- | -------------------------------------------------------- |
| Web interface | `https://karakeep.<tailnet>.ts.net`                      |
| Service port  | `3000`                                                   |
| Images        | `ghcr.io/karakeep-app/karakeep`                          |
|               | `ghcr.io/karakeep-app/karakeep-chrome:release`           |
|               | `getmeili/meilisearch:v1.55.0`                           |
| Data          | `./karakeep-data/data` (bookmarks, assets, and database) |
|               | `./karakeep-data/meilisearch` (search index)             |

## Before you start

Set these values in `.env`:

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `NEXTAUTH_URL`. Compose stops with an error if it is empty.
- **`NEXTAUTH_SECRET` and `MEILI_MASTER_KEY`.** Two different random values. Generate each with `openssl rand -base64 36`. Compose stops with an error if one of them is empty.

## Deviations from the standard setup

- **Service name.** The application service is called `web`, not `application`, and its container is `app-karakeep-web`.
- **Extra containers.** The stack runs `chrome`, a headless browser that fetches the pages, and `meilisearch` for the search. They use the default Compose network, and Karakeep reaches them by their service name through Docker's DNS. Keep `TS_ACCEPT_DNS` disabled, because MagicDNS cannot resolve these names.
- **Public address.** `compose.yaml` builds `NEXTAUTH_URL` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. Karakeep uses this address for the login and for the links in its emails.
- **Init process.** `init: true` runs a small init process in the `chrome` container, which cleans up finished browser processes.
- **Images are set in `compose.yaml`.** The stack does not use `IMAGE_URL`. `KARAKEEP_VERSION` in `.env` selects the version of the Karakeep image.
- **The containers read the whole `.env` file.** The `web` and `meilisearch` containers load `.env` through `env_file`. Every variable in that file is therefore present in their environment, except `TS_AUTHKEY`. `compose.yaml` sets it to an empty value for them, because only the `tailscale` container uses the auth key.
- **Init process.** `init: true` runs a small init process as the first process of the `chrome` container, as in the upstream Compose file. It cleans up the processes that the browser starts.

## First run

Open the web interface and sign up. The first account becomes the administrator. To stop others from registering afterwards, set `DISABLE_SIGNUPS=true` in `.env` and restart the stack.

## Upgrading

### Address in `.env`

`compose.yaml` now builds `NEXTAUTH_URL` from `SERVICE` and the new variable `TAILNET_NAME`, and ignores `NEXTAUTH_URL` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `NEXTAUTH_URL`.

If your current address is not `https://<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  web:
    environment:
      NEXTAUTH_URL: https://karakeep.example.com
```

### New search engine version

Earlier versions of this stack ran Meilisearch `v1.11.1`. The stack now runs `v1.55.0`, the version of the upstream Compose file, which cannot read the old search index. Your bookmarks are not in the index, so let Karakeep build a new one:

1. Stop the stack and move the old index away:

   ```bash
   docker compose down
   sudo mv karakeep-data/meilisearch karakeep-data/meilisearch-old
   ```

2. Start the stack with the updated `compose.yaml`:

   ```bash
   docker compose pull && docker compose up -d
   ```

3. Log in as an administrator, open **Admin settings > Background jobs**, select **Reindex all bookmarks**, and confirm. Until then, the search finds only new bookmarks.

4. When the search finds your bookmarks again, delete `karakeep-data/meilisearch-old`.

If you skip this, the `meilisearch` container restarts again and again with `Your database version (1.11.1) is incompatible`.

### Secrets

Earlier versions of this stack shipped sample values for `NEXTAUTH_SECRET` and `MEILI_MASTER_KEY` in `.env`. They are now empty, and you must set them. If you already replaced the sample values, keep your own. With a new `NEXTAUTH_SECRET`, everyone has to log in again.

## Links

- [Karakeep documentation](https://docs.karakeep.app/)
- [Karakeep source code](https://github.com/karakeep-app/karakeep)
