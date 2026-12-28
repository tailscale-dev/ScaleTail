# Twake Workplace

[Twake Workplace](https://twake.app/), formerly Cozy, is a self-hosted personal cloud with apps for files, photos, notes, and contacts. [Linagora](https://linagora.com/) develops it. Its server, `cozy-stack`, still has the old name, and it runs the apps, each at its own address.

This stack runs Twake Workplace with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md). Because Twake Workplace serves every app on its own host name, it adds one extra Tailnet device per app. The stack runs the personal cloud only. The other Twake apps, such as Chat and Mail, are not part of it.

## At a glance

| Item          | Value                                                                                                                                          |
| ------------- | ---------------------------------------------------------------------------------------------------------------------------------------------- |
| Web interface | `https://twakeworkplace.<tailnet>.ts.net` (login and API)                                                                                      |
| Apps          | `https://twakeworkplace-home.<tailnet>.ts.net`, `-settings`, and `-drive`, each its own device                                                 |
| Service port  | `8080`                                                                                                                                         |
| Images        | `cozy/cozy-stack`                                                                                                                              |
|               | `couchdb:3.5`                                                                                                                                  |
| Data          | `./twakeworkplace-data/app/etc` (admin passphrase hash and keys), `./twakeworkplace-data/app/data` (files), `./twakeworkplace-data/db` (CouchDB) |

## Before you start

Set these values in `.env`:

- **`TS_AUTHKEY`.** The stack starts four Tailnet devices with this key. Use a reusable key, because a single-use key only lets the first device join.
- **`COUCHDB_PASSWORD`.** The password of the database. Use letters and digits only, because it is part of an address. Compose stops with an error until it is set.
- **`COZY_ADMIN_PASSPHRASE`.** The passphrase for the `cozy-stack` command line. The image stores its hash at the first start. Compose stops with an error until it is set.

Remove any old devices called `twakeworkplace`, `twakeworkplace-home`, `twakeworkplace-settings`, or `twakeworkplace-drive` from the [Tailscale admin console](https://login.tailscale.com/admin/machines) first. A device that is still listed makes Tailscale name the new one `twakeworkplace-1`, and the addresses below stop matching.

## Deviations from the standard setup

- **Device name.** `SERVICE` in `.env` is `twakeworkplace`, the name of this directory without its hyphen. `cozy-stack` joins the instance name and the app name with a hyphen, so it rejects an instance name with a hyphen, such as `twake-workplace`. If you change `SERVICE`, use letters and digits only.
- **One device per app.** `cozy-stack` serves every app at `<SERVICE>-<app>.<tailnet>.ts.net` (the `flat` subdomain layout, set in the `cozy-config` entry of `compose.yaml`), and Tailscale Serve publishes one name per device. The stack therefore runs the `tailscale-home`, `tailscale-settings`, and `tailscale-drive` containers next to `tailscale`, each with its own device and its own state folder `./ts/state-<app>`. They have no `./config` folder, because their Serve configuration needs no file on the host. They forward to `cozy-stack` in the network of the `tailscale` container. Tailscale Serve keeps the `Host` header, which is how `cozy-stack` picks the app.
- **Extra container.** The `couchdb` container (`app-<service>-db`) runs the CouchDB database. It stays on the Compose network and joins neither the Tailnet nor the network of the `tailscale` container. The stack reaches it by the name `couchdb`. It uses CouchDB 3.5, because 3.3, the version that upstream uses, no longer gets security fixes.
- **Configuration file.** `compose.yaml` writes the `cozy-stack` configuration to `/etc/cozy/cozy.yml` with a `configs` entry. It is the configuration of the [upstream Compose repository](https://github.com/cozy/cozy-stack-compose), except that the administration port `6060` listens on the loopback address only, so your Tailnet cannot reach it.
- **Port 8080 on the Tailnet.** `cozy-stack` listens on all addresses of the `tailscale` container, so the sibling devices can reach it. The port is also reachable at the Tailscale IP address of the device when your Tailnet policy allows it, but `cozy-stack` needs a valid instance name in the `Host` header to answer.
- **No mail server.** The configuration has no mail relay, and the embedded Postfix is off. Twake Workplace cannot send e-mail, for example for sharing invitations and password resets.
- **Health check.** `cozy-stack` calls its own `/status` endpoint with `curl`. CouchDB calls its `/_up` endpoint with `curl`. Neither image defines a check.
- **Open files.** The `couchdb` container can have up to 65536 files open at the same time, as in the upstream Compose file.

## First run

Create your instance with the `cozy-stack` command line. Replace `<tailnet>.ts.net` with your [Tailnet DNS name](https://tailscale.com/kb/1217/tailnet-name), and use your own e-mail address, language, and time zone. The instance name must be `<SERVICE>.<tailnet>.ts.net`, the address of the main device:

```sh
docker exec app-twakeworkplace cozy-stack instances add \
  --apps home,settings,drive \
  --email you@example.com \
  --locale en \
  --tz Europe/Amsterdam \
  twakeworkplace.<tailnet>.ts.net
```

The command prints a link that ends in `?registerToken=...`. Open it in a browser on a device that is on your Tailnet, and choose your password. The first request can take up to a minute while Tailscale requests the certificates of the devices. Then open the apps at the addresses in the table above.

## Configuration

To use another app, such as `photos` or `notes`, give it a device and install it:

1. Copy the `tailscale-drive` block in `compose.yaml` and rename it to `tailscale-<app>`. Change `container_name`, `hostname`, and the state folder to match, then run `docker compose up -d`.
2. Install the app: `docker exec app-twakeworkplace cozy-stack apps install --domain twakeworkplace.<tailnet>.ts.net <app>`.

## Troubleshooting

- **A device is named `twakeworkplace-1`.** An older device with the same name is still in your Tailnet. Remove it in the admin console, delete the `./ts/state*` folders, and start the stack again.
- **`Domain name contains illegal characters`.** The instance name has a hyphen in its first part. Use a `SERVICE` without a hyphen.
- **The browser shows a certificate error on the first visit.** Wait up to a minute for each device and reload the page. Each of the four devices requests its own certificate.
- **`instances add` cannot install the apps.** `cozy-stack` downloads them from `apps-registry.cozycloud.cc`. A DNS filter such as AdGuard Home or Pi-hole can block that domain. Allow it in the filter, or uncomment the `dns` block of the `tailscale` service in `compose.yaml` to use the server from `DNS_SERVER`.
- **The certificate error stays, and the Tailscale log shows `rateLimited`.** Let's Encrypt limits new registrations to 10 per 3 hours for each IP address, and every device that starts without `./ts/state*` uses one, so this stack uses four. Keep the `./ts/state*` folders when you recreate the stack, and retry at the time the log gives.

## Upgrading

This stack was called Cozy, in `services/cozy`, with `SERVICE=cozy`. It moved to `services/twake-workplace`, and the default `SERVICE` is now `twakeworkplace`.

If you already run it, keep `SERVICE=cozy` in your `.env`. Your instance is named after the address of the main device, `cozy.<tailnet>.ts.net`, so a new `SERVICE` would start four new devices that do not match the instance. The data folder `./cozy-data` and the state folders `./ts/state*` then also stay as they are. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [Twake Workplace website](https://twake.app/)
- [Self-hosting with Docker](https://docs.cozy.io/en/tutorials/selfhosting/docker/)
- [cozy-stack documentation](https://docs.cozy.io/en/cozy-stack/)
- [cozy-stack source code](https://github.com/linagora/cozy-stack)
- [cozy-stack Docker Compose repository](https://github.com/cozy/cozy-stack-compose)
