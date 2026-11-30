# New Wallpaper Who Dis

[New Wallpaper Who Dis](https://newwallpaperwhodis.web.app/) is a wallpaper server that rotates a folder of images on browsers, tablets, TVs, and dashboards.

This stack runs New Wallpaper Who Dis with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                            |
| ------------- | ------------------------------------------------ |
| Web interface | `https://new-wallpaper-who-dis.<tailnet>.ts.net` |
| Service port  | `3000`                                           |
| Image         | `ghcr.io/upioneer/newwallpaperwhodis`            |
| Data          | `./wallpapers` (your wallpaper files)            |
|               | `./data` (settings and metadata)                 |

## Before you start

Nothing beyond the [Quick Start](../../README.md#quickstart).

## Deviations from the standard setup

- **Image is set in `compose.yaml`.** The stack does not use `IMAGE_URL`.
- **Data folders.** The data is in `./data` and `./wallpapers`, not in a `./new-wallpaper-who-dis-data` folder.
- **Service port.** The application listens on port `3000`. `SERVICEPORT` in `.env` is only the host port of the optional `ports` block.

## First run

1. Put your wallpapers in `./wallpapers`.
2. Open the web interface to manage the collection and the rotation profiles.
3. On each display device, open the player address from the web interface in a browser. You then control what the device shows from the web interface.

## Upgrading

This stack moved from `services/newwallpaperwhodis` to `services/new-wallpaper-who-dis`, and the default `SERVICE` changed from `newwallpaperwhodis` to `new-wallpaper-who-dis`. To keep your device, its address, and your data, keep `SERVICE=newwallpaperwhodis` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [New Wallpaper Who Dis website](https://newwallpaperwhodis.web.app/)
- [New Wallpaper Who Dis source code](https://github.com/upioneer/NewWallpaperWhoDis)
