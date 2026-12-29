# Swing Music

[Swing Music](https://swingmx.com/) is a music streaming server for your own audio files.

This stack runs Swing Music with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                   |
| ------------- | ------------------------------------------------------- |
| Web interface | `https://swing-music.<tailnet>.ts.net`                  |
| Service port  | `1970`                                                  |
| Image         | `ghcr.io/swingmx/swingmusic`                            |
| Data          | `./swing-music-data/app/config` (settings and database) |
|               | The folder in `MUSIC_DIR` (your music)                  |

## Before you start

Set `MUSIC_DIR` in `.env` to the absolute path of the folder on the Docker host that holds your music. Compose stops with an error if it is empty.

## Deviations from the standard setup

- **Music folder.** The stack also mounts a folder of the Docker host, `MUSIC_DIR` in `.env`, at `/music`.

## First run

Open the web interface and follow the setup. You create your account and select `/music` as your music folder.

## Upgrading

### New name

This stack moved from `services/swingmx` to `services/swing-music`, and the default `SERVICE` changed from `swingmusic` to `swing-music`. To keep your device, its address, and your data, keep `SERVICE=swingmusic` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

### Music folder

Earlier versions of this stack had the music folder in `compose.yaml`. It is now `MUSIC_DIR` in `.env`, and Compose stops with an error until you set it. Set it to the path in your current `compose.yaml`. Swing Music still finds the folder at `/music`, so your library stays the same.

## Links

- [Swing Music documentation](https://swingmx.com/guide/introduction.html)
- [Swing Music source code](https://github.com/swingmx/swingmusic)
