# File Browser

[File Browser](https://filebrowser.org/) is a web file manager for one folder on your server.

> [!WARNING]
> Upstream archived File Browser on September 1, 2026, and its README lists known security issues that will not be fixed. The image that this stack runs gets no security fixes, so it becomes more vulnerable over time as new flaws are found. Run it only on your tailnet, do not enable Tailscale Funnel for it, and move to a maintained alternative when you can. The command runner has been off by default since v2.33.8. Keep it off.

This stack runs File Browser with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                       |
| ------------- | ----------------------------------------------------------- |
| Web interface | `https://file-browser.<tailnet>.ts.net`                     |
| Service port  | `80`                                                        |
| Image         | `filebrowser/filebrowser:s6`                                |
| Data          | `./file-browser-data` (your files, `/srv` in the container) |
|               | `./file-browser-database` (users and settings)              |
|               | `./file-browser-config` (configuration)                     |

## Before you start

To manage an existing folder, point the `/srv` volume in `compose.yaml` at it. File Browser can change and delete everything in that folder.

## Deviations from the standard setup

- **Data folders.** The data is in `./file-browser-data`, `./file-browser-database`, and `./file-browser-config`, next to each other in this directory.

## First run

1. File Browser creates the user `admin` with a random password at the first start. Find it in the log:

   ```bash
   docker logs app-file-browser 2>&1 | grep "randomly generated password"
   ```

2. Open the web interface and log in.

3. Change the password, and review the users, permissions, and sharing settings before you use File Browser with important data.

The log line with the password looks like this:

![Initial admin password in the log](images/initial-admin-password-in-logs.png)

## Upgrading

This stack moved from `services/filebrowser` to `services/file-browser`, and the default `SERVICE` changed from `filebrowser` to `file-browser`. To keep your device, its address, and your data, keep `SERVICE=filebrowser` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [File Browser documentation](https://github.com/filebrowser/filebrowser/tree/master/docs)
- [File Browser source code](https://github.com/filebrowser/filebrowser)
