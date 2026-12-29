# SparkyFitness

[SparkyFitness](https://github.com/CodeWithCJ/SparkyFitness) is a tracker for food, exercise, water, sleep, and body measurements, with accounts for a whole family. Its license allows only non-commercial use.

SparkyFitness has no built-in Tailscale support, so this stack runs it with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                          |
| ------------- | -------------------------------------------------------------- |
| Web interface | `https://sparkyfitness.<tailnet>.ts.net`                       |
| API           | `https://sparkyfitness.<tailnet>.ts.net/api`                   |
| Service port  | `80`                                                           |
| Images        | `codewithcj/sparkyfitness:latest`                              |
|               | `codewithcj/sparkyfitness_server:latest`                       |
|               | `postgres:18-alpine`                                           |
| Data          | `./sparkyfitness-data/postgres` (PostgreSQL database)          |
|               | `./sparkyfitness-data/uploads` (profile pictures and photos)   |
|               | `./sparkyfitness-data/backup` (backups from the admin panel)   |

## Before you start

Set these values in `.env`. Compose stops with an error if one of them is empty.

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it.
- **`SPARKY_FITNESS_DB_PASSWORD`.** The password of the database. Generate one with `openssl rand -hex 32`. PostgreSQL applies it only when it first creates the database.
- **`SPARKY_FITNESS_API_ENCRYPTION_KEY`.** Encrypts the keys and tokens of the services that you connect. Generate one with `openssl rand -hex 32`, which gives the 64 hexadecimal characters that the server requires.
- **`BETTER_AUTH_SECRET`.** Signs the sessions and encrypts the two-factor secrets. Generate one with `openssl rand -base64 32`. Keep a copy, and do not change it later: everyone is then signed out, and users with two-factor authentication are locked out.

Also set `TZ` to your own time zone, because it decides on which day SparkyFitness files an entry.

## Deviations from the standard setup

- **Extra containers.** `application` is the web server, which serves the web interface and forwards the API to `server` (`app-sparkyfitness-server`). The server keeps its data in `db` (PostgreSQL, `app-sparkyfitness-db`). Both extra containers use the default Compose network, not the network of the `tailscale` container, so your Tailnet cannot reach them directly. The containers find each other by their Compose service names, so keep `TS_ACCEPT_DNS` disabled.
- **Two images, one version.** `IMAGE_URL` sets only the image of the web server. When you pin a version, use the same tag for the `server` image in `compose.yaml`.
- **Public address.** `SPARKY_FITNESS_FRONTEND_URL` is built from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. The server refuses sign-ins from any other address, so the optional `ports` block does not give a working sign-in from your local network.
- **Client addresses.** `SPARKY_FITNESS_TRUSTED_PROXY_HOPS=2` counts Tailscale Serve and the web server, so the server sees the Tailscale IP address of each device and limits failed sign-ins per device.
- **Database image.** Upstream pins PostgreSQL to `18.3-alpine`. This stack uses `18-alpine`, which also gets the later fixes for version 18.
- **No Garmin container.** Upstream has an optional container for Garmin Connect, which its Compose file leaves disabled as work in progress. This stack does not include it.
- **Time to stop.** The `server` container gets 20 seconds to stop instead of 10, because it takes up to 15 seconds to finish running work.

## First run

1. Open the web interface right after the first start and create an account. The first account becomes the admin, so anyone on your Tailnet who signs up before you gets that role.
2. Let the other users create their accounts. Then set `SPARKY_FITNESS_DISABLE_SIGNUP=true` in `.env` and run `docker compose up -d` to refuse new accounts.

The [mobile app](https://codewithcj.github.io/SparkyFitness/mobile-app/mobile-app) needs an HTTPS address, so use the address of the web interface on a phone that is connected to your Tailnet.

## Configuration

These settings in `.env` are optional. After a change, run `docker compose up -d`.

- **Admin.** The user with the email address in `SPARKY_FITNESS_ADMIN_EMAIL` becomes an admin when the server starts.
- **Email.** SparkyFitness sends password resets, sign-in links, and two-factor codes by email. Set `SPARKY_FITNESS_EMAIL_HOST` and the other `SPARKY_FITNESS_EMAIL_` values to turn it on.
- **Logs.** The server logs only errors by default. Set `SPARKY_FITNESS_LOG_LEVEL` to `INFO` or `DEBUG` to find the cause of a problem.

Upstream documents more settings, such as single sign-on, in [the environment variables reference](https://codewithcj.github.io/SparkyFitness/install/environment-variables). To use one of them, add it to the `environment` of the `server` service in a `compose.override.yaml`, as in [Keep your changes in an override file](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file).

## Links

- [SparkyFitness documentation](https://codewithcj.github.io/SparkyFitness/)
- [SparkyFitness Docker Compose guide](https://codewithcj.github.io/SparkyFitness/install/docker-compose)
- [SparkyFitness source code](https://github.com/CodeWithCJ/SparkyFitness)
