# Navidrome

[Navidrome](https://www.navidrome.org/) is a music server that streams your collection to its web player and to Subsonic-compatible apps.

This stack runs Navidrome with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                         |
| ------------- | ------------------------------------------------------------- |
| Web interface | `https://navidrome.<tailnet>.ts.net`                          |
| Service port  | `4533`                                                        |
| Image         | `deluan/navidrome:latest`                                            |
| Data          | `./navidrome-data/data` (database and cache)                  |
|               | The folder in `MUSIC_DIR` (your music, mounted read-only)     |

## Before you start

Set `MUSIC_DIR` in `.env` to the absolute path of the folder on the Docker host that holds your music. Compose stops with an error if it is empty.

## Deviations from the standard setup

- **Music folder.** The stack also mounts a folder of the Docker host, `MUSIC_DIR` in `.env`, at `/music`. Navidrome can only read it.
- **Time zone.** `compose.yaml` does not pass `TZ` to the container, because the image does not use it.

## First run

Open the web interface and create the administrator account. Navidrome then scans your music folder.

In Subsonic apps, use `https://navidrome.<tailnet>.ts.net` as the server address. The device must be connected to your Tailnet.

## Upgrading

Earlier versions of this stack had the music folder in `compose.yaml`. It is now `MUSIC_DIR` in `.env`, and Compose stops with an error until you set it. Set it to the path in your current `compose.yaml`. Navidrome still finds the folder at `/music`, so your library stays the same.

## Links

- [Navidrome documentation](https://www.navidrome.org/docs/)
- [Navidrome source code](https://github.com/navidrome/navidrome)
