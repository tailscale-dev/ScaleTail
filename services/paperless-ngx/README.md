# Paperless-ngx

[Paperless-ngx](https://docs.paperless-ngx.com/) is a document management system that turns scans and files into a searchable archive.

This stack runs Paperless-ngx with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                                                |
| ------------- | ------------------------------------------------------------------------------------ |
| Web interface | `https://paperless-ngx.<tailnet>.ts.net`                                             |
| Service port  | `80`                                                                                 |
| Images        | `ghcr.io/paperless-ngx/paperless-ngx`                                                |
|               | `docker.io/library/postgres`                                                         |
|               | `docker.io/library/redis`                                                            |
| Data          | `./paperless-ngx-data/consume` (inbox: Paperless-ngx imports files from this folder) |
|               | `./paperless-ngx-data/media` (your documents)                                        |
|               | `./paperless-ngx-data/data` (search index and logs)                                  |
|               | `./paperless-ngx-data/export` (exports)                                              |
|               | `./paperless-ngx-data/pgdata` (PostgreSQL database)                                  |
|               | `./paperless-ngx-data/redisdata` (Redis data)                                        |

## Before you start

Change these values in `.env`:

- **`PAPERLESS_SECRET_KEY`.** A long random value. Generate one with `openssl rand -hex 32`. Paperless-ngx uses it to sign session tokens. Compose stops with an error if it is empty.
- **`PAPERLESS_ADMIN_USER` and `PAPERLESS_ADMIN_PASSWORD`.** The administrator account that Paperless-ngx creates at the first start. The default user is `admin`. The password is empty, and Compose stops with an error until you set it.
- **`POSTGRES_PASSWORD`.** The password of the database. Compose stops with an error if it is empty.
- **`PAPERLESS_OCR_LANGUAGE`.** The language of your documents as a three-letter code, such as `eng` or `nld`.
- **`PAPERLESS_TIME_ZONE`.** Your time zone.

## Deviations from the standard setup

- **Extra containers.** The stack runs `db` (PostgreSQL) and `broker` (Redis). They use the default Compose network, and Paperless-ngx reaches them by their service name through Docker's DNS. Keep `TS_ACCEPT_DNS` disabled, because MagicDNS cannot resolve these names.
- **Service port.** `PAPERLESS_PORT=80` makes Paperless-ngx listen on port `80` and not on its default port `8000`.
- **HTTPS behind Tailscale Serve.** `PAPERLESS_PROXY_SSL_HEADER` tells Paperless-ngx that Tailscale Serve provides HTTPS.

## First run

Open the web interface and log in with the administrator account from `.env`. To import documents, upload them in the web interface or put them in `./paperless-ngx-data/consume`.

## Upgrading

### New folder name

This stack moved from `services/paperless` to `services/paperless-ngx`, and the default `SERVICE` changed from `paperless` to `paperless-ngx`. To keep your device, its address, and your data, keep `SERVICE=paperless` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

### Database password

Earlier versions of this stack did not pass `POSTGRES_PASSWORD` to Paperless-ngx, which always used the password `paperless`. The stack now passes it. If your stack works today, its database uses `paperless`, whatever `.env` says. Set `POSTGRES_PASSWORD=paperless` in `.env` before you update.

### Secrets in `.env`

Earlier versions of this stack had sample values for `PAPERLESS_SECRET_KEY`, `PAPERLESS_ADMIN_PASSWORD`, and `POSTGRES_PASSWORD` in `.env`. They are now empty, and Compose stops with an error until you set them. If you already run the stack, keep the values that you use now. This is required for the database password, because the database applies it only at the first start. If you kept the sample value, set `POSTGRES_PASSWORD=paperless` again. The database still uses it.

`PAPERLESS_ADMIN_PASSWORD` only creates the administrator at the first start. A new value does not change an existing account. If you still log in as `admin` with the password `changeme`, change the password in the web interface.

## Links

- [Paperless-ngx documentation](https://docs.paperless-ngx.com/)
- [Paperless-ngx source code](https://github.com/paperless-ngx/paperless-ngx)
