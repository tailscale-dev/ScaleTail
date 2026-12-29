# BookLore

[BookLore](https://github.com/booklore-app/booklore) is a book manager and browser reader, with Kobo and KOReader sync. Active development has moved to BookOrbit, and BookLore is in maintenance mode.

This stack runs BookLore with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                |
| ------------- | ---------------------------------------------------- |
| Web interface | `https://booklore.<tailnet>.ts.net`                  |
| Service port  | `6060`                                               |
| Images        | `ghcr.io/booklore-app/booklore:latest`                      |
|               | `lscr.io/linuxserver/mariadb`                        |
| Data          | `./data` (application data)                          |
|               | `./books` (book library, `/books1` in the container) |
|               | `./mariadb_config` (database)                        |

## Before you start

- **Set the database passwords.** `MYSQL_ROOT_PASSWORD` and `MYSQL_PASSWORD` in `.env` are empty. Give both a random value. Compose stops with an error until you set them.
- **Choose your book folder.** To use an existing collection, point the `/books1` volume in `compose.yaml` at your own folder. Otherwise the stack starts with an empty `./books` folder.

## Deviations from the standard setup

- **Extra container.** The stack runs a `mariadb` container for the database. It uses the default Compose network, and BookLore reaches it by its service name through Docker's DNS. Keep `TS_ACCEPT_DNS` disabled, because MagicDNS cannot resolve that name.
- **Data folders.** The data is in `./data`, `./books`, and `./mariadb_config`, not in a `./booklore-data` folder.
- **Service port.** BookLore listens on port `6060`. `SERVICEPORT` in `.env` is only the host port of the optional `ports` block.

## First run

Open the web interface and create the administrator account. Then create a library with `/books1` as its folder.

## Upgrading

Earlier versions of this stack used MariaDB 11.4. LinuxServer.io no longer updates its image for that version, so the stack now uses MariaDB 11.8. Your data stays in `./mariadb_config`, but MariaDB needs one extra command after the update:

1. Run `docker compose down` and make a copy of the `./mariadb_config` folder. MariaDB cannot go back to an older version with the upgraded folder, so you need this copy if you want to return to 11.4.
2. Start only the database with `docker compose up -d --wait mariadb`.
3. Run `docker compose exec mariadb mariadb-upgrade -u root`.
4. Start the rest of the stack with `docker compose up -d`.

If you already started the whole stack on the new version, run only step 3. The log of the container does not remind you of this step.

## Links

- [BookLore documentation and source code](https://github.com/booklore-app/booklore)
