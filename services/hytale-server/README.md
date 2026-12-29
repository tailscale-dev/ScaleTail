# Hytale Server

This stack runs a [Hytale](https://hytale.com/) game server with the community image [`deinfreu/hytale-server`](https://deinfreu.github.io/hytale-server-container/installation/container_installation/). A Hytale game licence is required.

This stack runs Hytale Server with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                          |
| ------------- | -------------------------------------------------------------- |
| Web interface | None                                                           |
| Game server   | `hytale-server.<tailnet>.ts.net`, UDP port `5520`              |
| Image         | `deinfreu/hytale-server:latest`                                |
| Data          | `./hytale-server-data` (game files, worlds, and configuration) |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

- **No Tailscale Serve.** The game uses UDP, which Tailscale Serve does not forward. The server listens on UDP port `5520` of the Tailscale IP address of the device, and the stack has no Serve configuration.
- **Machine ID.** The stack mounts `/etc/machine-id` of the Docker host read-only.
- **Interactive console.** The `application` container has `tty` and `stdin_open` enabled, so that you can attach to the server console.
- **Server settings.** `SERVER_IP`, `SERVER_PORT`, `PROD`, and `DEBUG` in `.env` are passed to the server.

## First run

1. Start the stack in the foreground the first time, without `-d`, because the server asks you to authenticate:

   ```bash
   docker compose up
   ```

2. Follow the authentication steps that the server prints. See the [installation notes of the image](https://deinfreu.github.io/hytale-server-container/installation/container_installation/).

3. Stop the stack with `Ctrl+C` and start it in the background with `docker compose up -d`.

4. In the game, connect to `hytale-server.<tailnet>.ts.net`. All players must be on your Tailnet, or you must share the device with them.

## Upgrading

### From the `experimental` image

This stack now uses the `latest` tag of the image, because upstream has not updated `experimental` since January 2026. The new image expects your world, settings, and login in `Server/` and no longer uses the `game` folder. It does not move them for you: without these steps, it asks you to download the server again and starts with an empty world.

Run these commands in the directory of this stack, before you update it. Replace `hytale-server-data` with the name of your data folder, which starts with the value of `SERVICE` in your `.env`.

1. Stop the stack and make a backup of the data folder:

   ```bash
   docker compose down
   sudo cp -a hytale-server-data hytale-server-data.backup
   ```

2. Move the server files out of `game`, and your world, settings, and login into `Server`:

   ```bash
   cd hytale-server-data
   sudo mv game/Server game/Assets.zip .
   sudo find . -mindepth 1 -maxdepth 1 ! -name Server ! -name game ! -name '*.zip' ! -name '.hytale*' -exec mv -t Server {} +
   cd ..
   ```

3. [Update the stack](../../documentation/manage-stacks.md#update-a-stack). When you keep your own `.env`, set `IMAGE_URL=deinfreu/hytale-server:latest` in it. Join the server and check your world, and then delete the backup and the `game` folder.

### From the `hytale` folder

This stack moved from `services/hytale` to `services/hytale-server`, and the default `SERVICE` changed from `hytale` to `hytale-server`. To keep your device, its address, and your data, keep `SERVICE=hytale` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [Hytale server container documentation](https://deinfreu.github.io/hytale-server-container/installation/container_installation/)
- [Hytale server container source code](https://github.com/deinfreu/hytale-server-container)
