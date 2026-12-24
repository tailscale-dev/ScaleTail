# Pocket ID

[Pocket ID](https://pocket-id.org/) is an OpenID Connect provider that signs users in with passkeys instead of passwords.

This stack runs Pocket ID with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                |
| ------------- | ------------------------------------ |
| Web interface | `https://pocket-id.<tailnet>.ts.net` |
| Service port  | `1411`                               |
| Image         | `ghcr.io/pocket-id/pocket-id:v3`     |
| Data          | `./pocket-id-data`                   |

## Before you start

- **Enable HTTPS certificates.** HTTPS certificates must be [enabled for your Tailnet](https://console.tailscale.com/admin/dns) (**DNS** > **HTTPS Certificates**). Passkeys only work over HTTPS.

- **Set `TAILNET_NAME` in `.env`.** Use your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `APP_URL`. Pocket ID uses that address for its OIDC issuer, its endpoints, and passkeys. Compose stops with an error if `TAILNET_NAME` is empty.

- **Set `ENCRYPTION_KEY` in `.env`.** Generate the key with `openssl rand -base64 32`. Compose stops with an error if it is empty.

- **Create the data folder.** Make the user from `PUID` and `PGID` in `.env` its owner. Docker creates missing folders as user `root`, and Pocket ID then stops with `isn't writable by user 1000:1000`.

  ```bash
  mkdir -p pocket-id-data
  sudo chown 1000:1000 pocket-id-data
  ```

## Deviations from the standard setup

- **The container reads the whole `.env` file.** The `application` container loads `.env` through `env_file`. Every variable in that file is therefore present in its environment, except `TS_AUTHKEY`. `compose.yaml` sets it to an empty value for it, because only the `tailscale` container uses the auth key.
- **Trusted proxy.** `TRUST_PROXY=true` in `.env` makes Pocket ID accept the client address that Tailscale Serve forwards.
- **User and group.** The `application` container runs as `PUID` and `PGID` from `.env` through the `user` setting. The image itself runs as user `65532` and does not read these variables.
- **Cache folder.** `CACHE_PATH` puts the cache in `./pocket-id-data/cache`. Only user `65532` can write to the default folder in the image. The cache needs no backup.

## First run

Open `https://pocket-id.<tailnet>.ts.net/setup` right after the first start, and create the administrator account and its first passkey. Until that account exists, everyone who can reach the device on your Tailnet can create it.

## Configuration

- **The address must match the device.** `APP_URL` is built from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. When they differ, Pocket ID sends clients to an address that does not exist, and passkey sign-in fails.

- **Use another name.** To serve Pocket ID at, for example, `https://id.<tailnet>.ts.net`, set `SERVICE=id`. Choose the name before users register passkeys, because a passkey is bound to the host name in `APP_URL`.

- **Rename an existing deployment.** The data folder is `./<SERVICE>-data`, so a new `SERVICE` value starts Pocket ID with an empty folder. Run `docker compose down`, change `SERVICE`, rename the folder (for example `mv pocket-id-data id-data`), and run `docker compose up -d`. Tailscale renames the existing device from the stored state, so you need no new auth key. A device that you renamed by hand in the admin console keeps that name.

- **Custom domains.** Tailscale Serve only serves the `ts.net` name of the device. A custom domain needs your own DNS and reverse proxy, which this stack does not include. Set the domain in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file), because `compose.yaml` ignores an `APP_URL` in `.env`:

  ```yaml
  services:
    application:
      environment:
        - APP_URL=https://id.example.com
  ```

- **Local network access.** The `ports` block stays commented out. If you enable it, the stack publishes plain HTTP on the Docker host, where passkeys do not work.

## Upgrading

### Pocket ID v3

Earlier versions of this stack ran Pocket ID v2. The first start of v3 converts the data, and v2 cannot read it afterwards. The only way back is a backup: stop the stack, replace the data folder with the backup, and set `IMAGE_URL` to the `v2` tag again.

Read the [upgrade guide](https://pocket-id.org/docs/setup/upgrade-to-v3) first. Among other changes, v3 keeps an email address on only one account when several accounts use it with different letter case, deletes custom claims with some reserved names, and moves API paths. Skip the steps of the guide about the container user, `PUID` and `PGID`, and the cache folder, because this stack handles them differently.

1. Before you update the files, stop the stack and back up the data folder:

   ```bash
   docker compose down
   sudo cp -a pocket-id-data pocket-id-v2-backup-data
   ```

2. Update `compose.yaml` and `.env`. Keep your values of `ENCRYPTION_KEY`, `PUID`, and `PGID`. If you keep your own `.env`, set `IMAGE_URL=ghcr.io/pocket-id/pocket-id:v3` in it.

3. Set the new variable `TAILNET_NAME` in `.env` to the Tailnet name from your current `APP_URL`, for example `tail1234`. `compose.yaml` now builds `APP_URL` from it and ignores an `APP_URL` in `.env`. The address must stay the same, because passkeys are bound to it. If your `APP_URL` is a custom domain, keep it as described in [Configuration](#configuration).

4. If you added other variables to `.env`, compare them with [what changed in v3](https://pocket-id.org/docs/setup/upgrade-to-v3#what-changed). Settings such as `APP_NAME` and `SMTP_HOST` now always override the web interface, and `DB_CONNECTION_STRING` names a folder instead of a file for SQLite.

5. Start the stack and follow the log. Pocket ID downloads its upgrade tool from GitHub, so the first start needs internet access.

   ```bash
   docker compose pull && docker compose up -d
   docker compose logs -f application
   ```

   The upgrade is done when the log shows `Upgraded to Pocket ID v3`.

6. When everything works, delete `pocket-id-v2-backup-data`.

You do not need to change the owner of the data folder, because v2 already gave it to `PUID` and `PGID`.

Pocket ID v3 refuses callback URLs that use plain `http://`, except for `localhost`. Serve those applications over HTTPS, or set `ALLOW_INSECURE_CALLBACK_URLS=true` in `.env`.

### Encryption key

Earlier versions of this stack had an empty `ENCRYPTION_KEY` in `.env`, and Compose started the stack without an error. Pocket ID then stopped at start. Compose now stops with an error until you set `ENCRYPTION_KEY`. If you already run the stack with a key, keep the value that you use now, because Pocket ID encrypts its stored data with it. If you use `ENCRYPTION_KEY_FILE`, set `ENCRYPTION_KEY` as well, because Compose still requires it.

## Links

- [Pocket ID installation](https://pocket-id.org/docs/setup/installation)
- [Pocket ID upgrade guide for v3](https://pocket-id.org/docs/setup/upgrade-to-v3)
- [Pocket ID environment variables](https://pocket-id.org/docs/configuration/environment-variables)
- [Pocket ID source code](https://github.com/pocket-id/pocket-id)
