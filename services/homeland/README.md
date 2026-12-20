# Homeland

[Homeland](https://github.com/abhixops/homeland) is a dashboard for your homelab, set up in one YAML file. It checks whether your apps are up, finds containers by their Docker labels, and shows metrics of the host.

Homeland has no built-in Tailscale support, so this stack runs it with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                      |
| ------------- | ---------------------------------------------------------- |
| Web interface | `https://homeland.<tailnet>.ts.net`                        |
| Service port  | `3000`                                                     |
| Image         | `ghcr.io/abhixops/homeland:latest`                         |
| Data          | `./homeland-data/configs/` (`homepage.yaml`, the settings) |
|               | `./homeland-data/icons/` (icons downloaded from selfh.st)  |

## Before you start

Homeland needs its settings file before the first start. Run the commands from this directory. The folders are named after `SERVICE`, so use `<SERVICE>-data` if you changed it.

1. Create the data folders, and make user `1000` the owner of the icon folder. Docker creates missing folders as user `root`. Homeland runs as user `1000`, so it cannot save icons in a folder that `root` owns. It then logs `failed to write default icon: ... permission denied` and shows no icons.

   ```bash
   mkdir -p homeland-data/configs homeland-data/icons
   sudo chown 1000:1000 homeland-data/icons
   ```

2. Create `homeland-data/configs/homepage.yaml`, for example with the content below, and replace the example app with your own. Without the file, Homeland stops with `failed to load config from configs/homepage.yaml` and the container keeps restarting.

   ```yaml
   settings:
     title: "Homeland"
     port: 3000
     auth:
       enabled: false

   groups:
     - name: Tailnet
       apps:
         - name: Jellyfin
           url: https://jellyfin.<tailnet>.ts.net
           icon: jellyfin
           description: Media server
           healthcheck:
             type: http
             endpoint: /health
   ```

3. Set `DOCKER_GID` in `.env` to the group that owns the Docker socket. Find it with `stat -c '%g' /var/run/docker.sock`. With the wrong group, Homeland logs `Docker daemon not reachable: permission denied` and shows no containers.

## Deviations from the standard setup

- **Host access.** As in the [upstream Compose file](https://github.com/abhixops/homeland/blob/master/docker-compose.yml), Homeland reads the Docker socket for Docker discovery and the container count, and the `/proc` and `/sys` folders of the host for its metrics, all read-only. It runs as user `1000`, so `group_add` gives it the group in `DOCKER_GID`. The `:ro` flag only makes the socket file read-only. It does not limit what the service can do through the Docker API, so treat access to the socket as root access to the Docker host. If you do not use Docker discovery, remove the socket line and `group_add` from `compose.yaml`.
- **MagicDNS.** `TS_ACCEPT_DNS=true` is on. Homeland checks each app from the container, at the same `url` that your browser opens, so the container must resolve MagicDNS names such as `jellyfin.<tailnet>.ts.net`. The stack has no other containers that need Docker's DNS. See [DNS](../../documentation/standard-setup.md#dns).

## First run

1. Open the web interface. It shows the apps from `homepage.yaml` with a status dot for each, and the metrics of the Docker host.
2. Add your apps and bookmarks to `homeland-data/configs/homepage.yaml`. Homeland applies a saved change without a restart, except a new `port`. The [example configuration](https://github.com/abhixops/homeland/blob/master/configs/homepage.yaml) shows all sections.

## Configuration

- **Addresses of your apps.** Your browser opens the `url` of an app, and Homeland checks the same address from the container. Use an address that both can reach, such as the MagicDNS name or Tailscale IP address of a Tailnet device, or a LAN address. `localhost` is this stack, not the Docker host. Your Tailnet policy must allow this device to reach the apps that it checks.
- **Login.** Homeland has no login by default, so everyone who can reach the device in your Tailnet can open it. To add one, set `auth.enabled: true` with your own `username` and `password` in `homepage.yaml`. The upstream example uses `admin` and `changeme`, so do not copy those.
- **Port.** Keep `port: 3000` in `homepage.yaml`. Tailscale Serve and the health check in `compose.yaml` use that port.
- **Docker discovery.** Containers with `homepage.*` labels appear on the dashboard without an entry in `homepage.yaml`. See [Docker Auto-Discovery](https://github.com/abhixops/homeland#-docker-auto-discovery) for the labels.

## Troubleshooting

- **A change to `homepage.yaml` does not show.** Homeland watches the file that it found at the start. A program that saves by writing a new file and renaming it over the old one, as `sed -i` does, ends that watch, and later changes no longer apply on their own. Select the **Reload configuration** button on the dashboard after each change, or run `docker compose restart application` to watch the new file.

## Links

- [Homeland documentation](https://github.com/abhixops/homeland#readme)
- [Homeland example configuration](https://github.com/abhixops/homeland/blob/master/configs/homepage.yaml)
- [Homeland source code](https://github.com/abhixops/homeland)
