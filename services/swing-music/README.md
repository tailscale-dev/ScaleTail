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
|               | The folder that you mount at `/music` (your music)      |

## Before you start

Replace `/path/to/music` in `compose.yaml` with the absolute path of the folder on the Docker host that holds your music.

## Deviations from the standard setup

- **Music folder.** `compose.yaml` also mounts a folder of the Docker host, `/path/to/music`, at `/music`. You set it before the first start.

## First run

Open the web interface and follow the setup. You create your account and select `/music` as your music folder.

## Upgrading

This stack moved from `services/swingmx` to `services/swing-music`, and the default `SERVICE` changed from `swingmusic` to `swing-music`. To keep your device, its address, and your data, keep `SERVICE=swingmusic` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [Swing Music documentation](https://swingmx.com/guide/introduction.html)
- [Swing Music source code](https://github.com/swingmx/swingmusic)
