# zurg

[zurg](https://zurg.debridmediamanager.com/) serves a Real-Debrid library as a WebDAV folder, with a dashboard to manage it. Plex, Jellyfin, Emby and Infuse read the folder like a normal drive, while the files stay on Real-Debrid and stream when played. zurg is free, closed-source software.

This stack runs zurg with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                    |
| ------------- | -------------------------------------------------------- |
| Web interface | `https://zurg.<tailnet>.ts.net`                          |
| WebDAV        | `https://zurg.<tailnet>.ts.net/dav/`                     |
| Service port  | `9999`                                                   |
| Image         | `ghcr.io/debridmediamanager/zurg-public`                 |
| Data          | `./zurg-data/config/` (config.yml, library cache, logs) |

## Before you start

- **Real-Debrid token.** Set `ZURG_TOKEN` in `.env` to your API token from <https://real-debrid.com/apitoken>. Compose stops with an error until it is set.

## Deviations from the standard setup

- **Start command.** zurg reads its token only from `config.yml`, which its first start creates in `./zurg-data/config/`. The application starts through a short shell command that writes `ZURG_TOKEN` into `config.yml` on every later start, so a token changed in `.env` takes effect.

## First run

Open the web interface. zurg loads your library in the first minute or two, and the dashboard shows it. To give Plex, Jellyfin or Emby a folder to scan, mount `https://zurg.<tailnet>.ts.net/dav/` with rclone (WebDAV, vendor `other`) on the media server's host. Other settings are in `./zurg-data/config/config.yml` and on the dashboard's Config page.

## Links

- [zurg documentation](https://notes.debridmediamanager.com/zurg/)
- [zurg releases](https://github.com/debridmediamanager/zurg-public)
