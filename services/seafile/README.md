# Seafile

[Seafile Community Edition](https://www.seafile.com/en/product/seafile_on_premise/) is a file synchronisation and sharing platform that stores files in libraries.

This stack runs Seafile with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                    |
| ------------- | -------------------------------------------------------- |
| Web interface | `https://seafile.<tailnet>.ts.net`                       |
| Service port  | `80`                                                     |
| Images        | `seafileltd/seafile-mc:13.0-latest`                      |
|               | `mariadb:10.11`                                          |
|               | `memcached:1.6`                                          |
| Data          | `./seafile-data` (Seafile, set by `SEAFILE_VOLUME`)      |
|               | `./db` (MariaDB database, set by `SEAFILE_MYSQL_VOLUME`) |

## Before you start

Set these values in `.env`. Compose stops with an error if one of the first four items is empty:

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it.
- **`INIT_SEAFILE_MYSQL_ROOT_PASSWORD` and `SEAFILE_MYSQL_DB_PASSWORD`.** The passwords of the database. Use random values of letters and digits.
- **`INIT_SEAFILE_ADMIN_EMAIL` and `INIT_SEAFILE_ADMIN_PASSWORD`.** The administrator account that Seafile creates at the first start. The address does not need to exist, unless you configure email notifications later.
- **`JWT_PRIVATE_KEY`.** A random value of at least 32 characters. Generate one with `openssl rand -base64 40`.
- **`SEAFILE_VOLUME` and `SEAFILE_MYSQL_VOLUME`.** The data folders. Change them to store the data elsewhere.

MariaDB and Seafile apply the database passwords only at the first start.

## Deviations from the standard setup

- **Service names.** The application service is called `seafile`, not `application`, and its container is named `app-seafile`.
- **Extra containers.** The stack runs `db` (MariaDB) and `memcached`. They use the default Compose network, and Seafile reaches them by their service name through Docker's DNS. Keep `TS_ACCEPT_DNS` disabled, because MagicDNS cannot resolve these names. Memcached starts with `memcached -m 256`, which limits its cache to 256 MB.
- **Images are set in `.env`.** The stack does not use `IMAGE_URL`. `SEAFILE_IMAGE`, `SEAFILE_DB_IMAGE`, and `SEAFILE_MEMCACHED_IMAGE` select the images. Keep the Memcached image on a Debian-based tag, because its health check needs `perl`, which Alpine tags lack.
- **Public address.** `compose.yaml` builds `SEAFILE_SERVER_HOSTNAME` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. Seafile uses this address for uploads, downloads, and share links.
- **Small deployment.** The stack is meant for a handful of users. It leaves out the SeaDoc, Collabora, and notification servers, and it uses Memcached instead of Redis.
- **Data folders.** The data is in `./seafile-data` and `./db`.

## First run

Open the web interface and log in with the administrator account from `.env`.

## Troubleshooting

### Seafile cannot connect to the database

Seafile waits for the database before it starts and logs nothing while it waits. The Seafile container stays up, turns `unhealthy`, and the web interface answers `502 Bad Gateway`. Two causes are common.

**`TS_ACCEPT_DNS=true` is enabled.** With this setting, Tailscale replaces Docker's DNS, and the names `db` and `memcached` no longer resolve. Check whether the names resolve:

```bash
docker compose exec seafile getent hosts db memcached
```

If the command prints nothing, comment out `TS_ACCEPT_DNS` in `compose.yaml` and run `docker compose up -d`. Seafile does not need MagicDNS, and Tailscale Serve works without this setting.

**The database passwords changed after the first start.** Later changes in `.env` do not reach the existing database, so Seafile can no longer log in, and `docker logs app-seafile-db` shows `Access denied for user`. Restore the original passwords. On a new installation without data, you can instead stop the stack, delete the folders from `SEAFILE_MYSQL_VOLUME` and `SEAFILE_VOLUME`, and start again.

## Upgrading

### Address and administrator in `.env`

`compose.yaml` now builds the address of Seafile from `SERVICE` and the new variable `TAILNET_NAME`, and ignores `SEAFILE_SERVER_HOSTNAME` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `SEAFILE_SERVER_HOSTNAME`.

If your current host name is not `<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  seafile:
    environment:
      - SEAFILE_SERVER_HOSTNAME=seafile.example.com
```

If you also enabled SeaDoc or the notification server, set `SEADOC_SERVER_URL=https://seafile.example.com/sdoc-server` or `NOTIFICATION_SERVER_URL=https://seafile.example.com/notification` in the same list. They no longer follow `SEAFILE_SERVER_HOSTNAME`.

`INIT_SEAFILE_ADMIN_EMAIL` is now empty as well, and Compose stops with an error until you set it. Keep the value that you use now. Seafile uses it only while no administrator exists, so it does not change an existing account.

### Secrets in `.env`

Earlier versions of this stack had sample values for `INIT_SEAFILE_MYSQL_ROOT_PASSWORD`, `SEAFILE_MYSQL_DB_PASSWORD`, and `INIT_SEAFILE_ADMIN_PASSWORD` in `.env`. They are now empty, and Compose stops with an error until you set them. If you already run the stack, keep the values that you use now. This is required for the database password, because the database applies it only at the first start. If you kept the sample value, set `SEAFILE_MYSQL_DB_PASSWORD=REPLACE_WITH_RANDOM_ALPHANUMERIC_PASSWORD` again. The database still uses it.

`INIT_SEAFILE_ADMIN_PASSWORD` only creates the administrator at the first start. A new value does not change an existing account. If you kept the sample value, change the password of the administrator in the web interface.

## Links

- [Seafile Docker setup](https://manual.seafile.com/latest/setup/setup_ce_by_docker/)
- [Seafile administration manual](https://manual.seafile.com/latest/)
- [Seafile source code](https://github.com/haiwen/seafile)
