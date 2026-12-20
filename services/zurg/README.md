# zurg

[zurg](https://zurg.debridmediamanager.com/) serves your Real-Debrid library as a WebDAV folder for Plex, Jellyfin, Emby and Infuse. zurg is free and closed-source, so you cannot inspect its source code to see how it handles your Real-Debrid token.

This stack runs zurg with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                    |
| ------------- | -------------------------------------------------------- |
| Web interface | `https://zurg.<tailnet>.ts.net`                          |
| WebDAV        | `https://zurg.<tailnet>.ts.net/dav/`                     |
| Service port  | `9999`                                                   |
| Image         | `ghcr.io/debridmediamanager/zurg-public:v1.0.2`          |
| Data          | `./zurg-data/config/` (config.yml, library cache, logs) |

## Before you start

- **Tailnet access.** Limit access to trusted devices before starting zurg. The dashboard shows your token until you [set a login](#configuration).
- **Real-Debrid token.** Set `ZURG_TOKEN` in `.env` to your API token from <https://real-debrid.com/apitoken>. Compose stops with an error until it is set.

## Deviations from the standard setup

- **Start command.** zurg reads its token only from `config.yml`, which its first start creates in `./zurg-data/config/`. The application starts through a short shell command that writes `ZURG_TOKEN` into `config.yml` on every later start, so a token changed in `.env` takes effect.

## First run

Open the web interface. zurg loads your library in the first minute or two, and the dashboard shows it. To give Plex, Jellyfin or Emby a folder to scan, mount `https://zurg.<tailnet>.ts.net/dav/` with rclone (WebDAV, vendor `other`) on the media server's host. Other settings are in `./zurg-data/config/config.yml` and on the dashboard's Config page.

## Configuration

**Dashboard and WebDAV login.** By default, any Tailnet device that can reach zurg can read your Real-Debrid token on the dashboard's Config page.

To require a login, open `./zurg-data/config/config.yml` in a text editor. Set `username` and `password` as top-level keys, each on its own line. The file may lack a final newline, so appending with `echo >>` can join two settings and prevent zurg from starting. Run `docker compose restart application` and set the same username and password on your rclone WebDAV remote.

## Links

- [zurg documentation](https://notes.debridmediamanager.com/zurg/)
- [zurg releases](https://github.com/debridmediamanager/zurg-public)
