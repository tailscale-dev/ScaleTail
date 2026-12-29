# Ghost

[Ghost](https://ghost.org/) is a publishing platform for blogs and newsletters.

This stack runs Ghost with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                                                               |
| ------------- | --------------------------------------------------------------------------------------------------- |
| Web interface | `https://ghost.<tailnet>.ts.net` (site) and `https://ghost.<tailnet>.ts.net/ghost` (administration) |
| Service port  | `2368`                                                                                              |
| Images        | `ghost:6-alpine`                                                                                    |
|               | `mysql:8.4`                                                                                         |
| Data          | `./ghost-data/ghost` (themes, images, and settings)                                                 |
|               | `./ghost-data/db` (MySQL database)                                                                  |

## Before you start

- **Set `TAILNET_NAME` in `.env`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address of the site, `https://<SERVICE>.<TAILNET_NAME>.ts.net`, from it, as `url`. Compose stops with an error if it is empty.
- **Set `MYSQL_ROOT_PASSWORD` in `.env`.** The password of the MySQL `root` user, which Ghost uses to connect to the database. Compose stops with an error if it is empty.
- **Set up email, or turn off device verification.** After your first login, Ghost asks for a code from an email when you log in from a new device. Without email delivery, that login fails with `Failed to send email`. Set the values in [Configuration](#configuration), or set `STAFF_DEVICE_VERIFICATION=false`.

## Deviations from the standard setup

- **Extra container.** The stack runs a `db` container with MySQL, named `db-ghost`. It uses the default Compose network, and Ghost reaches it by its service name through Docker's DNS. Keep `TS_ACCEPT_DNS` disabled, because MagicDNS cannot resolve that name.
- **Public address.** `compose.yaml` builds `url` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. Ghost builds its links and redirects from this address.
- **Service port.** Ghost listens on port `2368`. `SERVICEPORT` in `.env` is only the host port of the optional `ports` block.

## First run

Open `https://ghost.<tailnet>.ts.net/ghost` and create the first account, which becomes the owner of the site.

## Configuration

- **Email.** Ghost sends login codes, staff invites, password resets, and the sign-in links of members by email. Set `SMTP_HOST`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD`, and `SMTP_FROM_EMAIL` in `.env`, and run `docker compose up -d`. `SMTP_SECURE=false` uses STARTTLS when the server offers it, usually on port `587`. `SMTP_SECURE=true` uses TLS from the start, usually on port `465`.
- **Newsletters.** Ghost sends newsletters only through [Mailgun](https://docs.ghost.org/faq/mailgun-newsletters/), which you set up in the administration. The `SMTP_` values do not apply to them.
- **Device verification.** By default, Ghost asks a staff user for a code from an email at each login from a new device, except at their first login. Without email delivery, set `STAFF_DEVICE_VERIFICATION=false` in `.env`, and run `docker compose up -d`. Users then log in with only their password, even when two-factor authentication is required in the settings of the site.

## Upgrading

### Address in `.env`

`compose.yaml` now builds `url` from `SERVICE` and the new variable `TAILNET_NAME`, and ignores `GHOST_URL` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `GHOST_URL`.

If your current address is not `https://<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  application:
    environment:
      url: https://blog.example.com
```

### From Ghost 5 to Ghost 6

Earlier versions of this stack ran Ghost 5, which gets no more security fixes, and MySQL 8.0. The stack now runs Ghost 6 and MySQL 8.4. Neither change can be undone without a backup.

1. Export your content in **Settings > Import/Export**, and check your theme with [GScan](https://gscan.ghost.org/). Ghost 6 no longer supports AMP pages, and a theme can load at most 100 posts at a time.

2. While `IMAGE_URL` is still `ghost:5-alpine`, update to the last release of Ghost 5:

   ```bash
   docker compose pull && docker compose up -d
   ```

3. When the site works, stop the stack and copy the data folder:

   ```bash
   docker compose down
   sudo cp -a ghost-data ghost-data-backup
   ```

4. Set `IMAGE_URL=ghost:6-alpine` in `.env`, use the new `compose.yaml`, and start the stack. Ghost and MySQL update the database themselves:

   ```bash
   docker compose pull && docker compose up -d
   ```

See the [Ghost 6 changes](https://docs.ghost.org/changes) for the full list.

### Database password

Earlier versions of this stack had the password `example` for the MySQL `root` user in `compose.yaml`. The password is now `MYSQL_ROOT_PASSWORD` in `.env`. It is empty, and Compose stops with an error until you set it. If you already run the stack, set it to the password that you use now, because the database applies it only at the first start. If you kept the sample value, set `MYSQL_ROOT_PASSWORD=example` again. The database still uses it.

### Email settings

`compose.yaml` now sets the email settings and the device verification of Ghost from `.env`. These values replace the ones in a `config.production.json`, also when they are empty. If you did not change either setting yourself, you do not have to do anything. Otherwise:

- **Email.** Move your settings, such as `mail__` variables in a `compose.override.yaml`, to the `SMTP_` values in `.env`. If you used `mail__options__service`, set `SMTP_HOST` to the mail server of that provider.
- **Device verification.** If you turned off `security.staffDeviceVerification` in a `config.production.json`, set `STAFF_DEVICE_VERIFICATION=false` in `.env`.

## Links

- [Ghost documentation](https://ghost.org/docs/)
- [Ghost Docker image](https://hub.docker.com/_/ghost)
- [Ghost source code](https://github.com/TryGhost/Ghost)
