# copyparty

[copyparty](https://github.com/9001/copyparty) is a file server with resumable uploads, browser access, and WebDAV.

This stack runs copyparty with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                                |
| ------------- | -------------------------------------------------------------------- |
| Web interface | `https://copyparty.<tailnet>.ts.net`                                 |
| Service port  | `3923`                                                               |
| Image         | `copyparty/ac`                                                       |
| Data          | The folder in `SHARE_DIR`, mounted at `/w` (your files)              |
|               | `./config` (copyparty configuration folder, `/cfg` in the container) |

## Before you start

- **Choose the folder to share.** Set `SHARE_DIR` in `.env` to the absolute path of an existing folder on the Docker host. User `1000` needs write access to it. Compose stops with an error if it is empty.
- **Set the password.** Set `COPYPARTY_PASSWORD` in `.env` to the password of the account `admin`. Generate one with `openssl rand -hex 32`. Compose stops with an error if it is empty. Use letters and digits only: copyparty reads the password from one line of its configuration file, and it cuts a line at a `#` that follows two spaces. To change the password later, edit `.env` and run `docker compose up -d --force-recreate`.

## Deviations from the standard setup

- **Configuration in `compose.yaml`.** The `copyparty-config` block is the copyparty configuration file. It defines the account and gives it read and write access to the shared folder. Compose writes it to `./config/copyparty.conf` when it creates the container. That file holds the password as plain text, and every user of the Docker host can read it.
- **Fixed user.** The `application` container runs as user and group `1000` through the `user` setting.
- **Shared configuration folder.** copyparty mounts `./config`, the folder that also holds the Tailscale configuration files.
- **Memory allocator.** `LD_PRELOAD` in `compose.yaml` names a library that does not exist, so it has no effect. Replace `NOPE` with `2` to make copyparty faster, at the cost of more memory.
- **Time to stop.** The container gets 15 seconds to stop instead of 10, so that copyparty can finish the thumbnails that it is making.

## First run

Open the web interface and log in as `admin` with the value of `COPYPARTY_PASSWORD` in `.env`. copyparty then shows the files of your folder.

## Upgrading

### Password

Earlier versions of this stack created the account `admin` with the password `changeme` in `compose.yaml`. The password is now in `.env`, and Compose stops with an error until you set `COPYPARTY_PASSWORD`. If you changed the password in `compose.yaml`, move it to `.env`. If you kept `changeme`, set `COPYPARTY_PASSWORD=changeme` to keep the same login, or choose a new password. Then run `docker compose up -d --force-recreate`. A restart or a plain `docker compose up -d` keeps the old configuration file, so the old password stays valid.

### Shared folder

Earlier versions of this stack had the shared folder in `compose.yaml`. It is now `SHARE_DIR` in `.env`, and Compose stops with an error until you set it. Set it to the path in your current `compose.yaml`.

## Links

- [copyparty documentation and source code](https://github.com/9001/copyparty)
