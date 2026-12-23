# Formbricks

[Formbricks](https://formbricks.com/) is a survey and feedback platform for websites, apps, and links.

This stack runs Formbricks with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                    |
| ------------- | -------------------------------------------------------- |
| Web interface | `https://formbricks.<tailnet>.ts.net`                    |
| Service port  | `3000`                                                   |
| Images        | `ghcr.io/formbricks/formbricks:4.9.7`                    |
|               | `pgvector/pgvector:pg17`                                 |
|               | `valkey/valkey:8`                                        |
| Data          | `./formbricks-data/postgres` (PostgreSQL database)       |
|               | `./formbricks-data/redis` (Valkey data)                  |
|               | `./formbricks-data/saml-connection` (SAML configuration) |

## Before you start

Set these values in `.env`:

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `WEBAPP_URL` and `NEXTAUTH_URL`. Compose stops with an error if it is empty.
- **`POSTGRES_PASSWORD`.** The password of the database, with letters and digits only. `DATABASE_URL` in `.env` contains it. Compose stops with an error if it is empty.
- **`NEXTAUTH_SECRET`, `ENCRYPTION_KEY`, and `CRON_SECRET`.** Three different random values. Generate each with `openssl rand -hex 32`. Compose stops with an error if one of them is empty.
- **The `SMTP_*` and `MAIL_FROM` values.** The details of your mail server, if Formbricks should send email. The sample values do not work.

## Deviations from the standard setup

- **Service name.** The application service is called `formbricks`, not `application`.
- **Extra containers.** The stack runs `postgres` and `redis` (Valkey). They use the default Compose network, and Formbricks reaches them by their service name through Docker's DNS. Keep `TS_ACCEPT_DNS` disabled, because MagicDNS cannot resolve these names.
- **Pinned version.** The stack pins Formbricks to `4.9.7`. Formbricks 5.0 and later also need the Cube, Hub, and SpiceDB services, which this stack does not include. See the [upstream Compose file](https://github.com/formbricks/formbricks/blob/main/docker/docker-compose.yml) before you upgrade.
- **Public address.** `compose.yaml` builds `WEBAPP_URL` and `NEXTAUTH_URL` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. Formbricks uses this address for the login, for survey links, and for the links in its emails.
- **No separate address for surveys.** The stack does not set `PUBLIC_URL`. Upstream uses it for a second domain that shows only surveys. When `PUBLIC_URL` is the same as `WEBAPP_URL`, Formbricks answers `404` for the login and for all administration pages.
- **Email verification and password reset are off.** `.env` sets `EMAIL_VERIFICATION_DISABLED="1"` and `PASSWORD_RESET_DISABLED="1"`, so Formbricks works without a mail server.

## First run

The first start takes about three minutes, because Formbricks prepares its database. Then open the web interface and create the first account, which becomes the owner of the organisation.

## Upgrading

### Address in `.env`

`compose.yaml` now builds `WEBAPP_URL` and `NEXTAUTH_URL` from `SERVICE` and the new variable `TAILNET_NAME`, and ignores `TS_URL`, `WEBAPP_URL`, `NEXTAUTH_URL`, and `PUBLIC_URL` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `TS_URL`.

If you kept `WEBAPP_URL=http://${TS_URL}:3000`, the address changes from `http://<SERVICE>.<TAILNET_NAME>.ts.net:3000` to `https://<SERVICE>.<TAILNET_NAME>.ts.net`:

- Everyone has to open the new address and log in again.
- Formbricks creates new survey links with the new address. Change the `appUrl` of websites and apps that load surveys from the old address.
- If you use a login provider, such as GitHub or Google, change the callback address there.

If your current address is another one, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  formbricks:
    environment:
      - WEBAPP_URL=https://formbricks.example.com
      - NEXTAUTH_URL=https://formbricks.example.com
```

If you use a second domain for surveys, add `PUBLIC_URL` with that address to the same list.

### Secrets in `.env`

Earlier versions of this stack shipped sample values for `NEXTAUTH_SECRET`, `ENCRYPTION_KEY`, and `CRON_SECRET` in `.env`. They are now empty, and you must set them.

- If you already replaced the sample values, keep your own.
- If your `.env` still has the sample values, set new ones. With a new `NEXTAUTH_SECRET`, everyone has to log in again. Formbricks uses `ENCRYPTION_KEY` for two-factor authentication and for single-use links of link surveys, so existing ones stop working with a new key.

Earlier versions also had the database password `postgres` in `compose.yaml` and in `DATABASE_URL`. The password is now `POSTGRES_PASSWORD` in `.env`. It is empty, and Compose stops with an error until you set it. If you already run the stack, set it to the password that you use now, because the database applies it only at the first start. If you kept the sample value, set `POSTGRES_PASSWORD=postgres` again. The database still uses it. If your `.env` is older, also replace the password in `DATABASE_URL` with `${POSTGRES_PASSWORD}`.

## Links

- [Formbricks self-hosting documentation](https://formbricks.com/docs/self-hosting/overview)
- [Formbricks source code](https://github.com/formbricks/formbricks)
