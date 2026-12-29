# NextExplorer

[NextExplorer](https://github.com/nxzai/NextExplorer) is a web file manager for the folder you give it.

This stack runs NextExplorer with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                                     |
| ------------- | ------------------------------------------------------------------------- |
| Web interface | `https://nextexplorer.<tailnet>.ts.net`                                   |
| Service port  | `3000`                                                                    |
| Image         | `nxzai/explorer:latest`                                                   |
| Data          | `./config` (configuration and database)                                   |
|               | `./cache` (thumbnails and unfinished uploads)                             |
|               | The folder from `ACCESS_PATH` (your files, `/mnt/Files` in the container) |

## Before you start

Set these values in `.env`:

- **`ACCESS_PATH`.** The absolute path of the folder on the Docker host that NextExplorer should show.
- **`SESSION_SECRET`.** A long random value. Generate one with `openssl rand -base64 32`. Compose stops with an error if it is empty.
- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `PUBLIC_URL`. Compose stops with an error if it is empty.

## Deviations from the standard setup

- **Shared configuration folder.** NextExplorer stores its configuration in `./config`, the folder that also holds the Tailscale configuration files.
- **Data folders.** The data is in `./config` and `./cache`, not in a `./nextexplorer-data` folder.
- **Public address.** `compose.yaml` builds `PUBLIC_URL` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. NextExplorer uses this address for its cookies and share links, so open the web interface at this address.
- **User and group.** `PUID` and `PGID` come from `.env`.

## First run

Open the web interface. NextExplorer asks you to create the first account.

## Upgrading

### Address in `.env`

`compose.yaml` now builds `PUBLIC_URL` from `SERVICE` and the new variable `TAILNET_NAME`, and ignores `PUBLIC_URL` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `PUBLIC_URL`.

If your current address is not `https://<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  application:
    environment:
      - PUBLIC_URL=https://files.example.com
```

### New folder name

This stack moved from `services/next-explorer` to `services/nextexplorer`, and the default `SERVICE` changed from `file-explorer` to `nextexplorer`. To keep your device, its address, and your data, keep `SERVICE=file-explorer` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

### Secrets in `.env`

Earlier versions of this stack had a sample value for `SESSION_SECRET` in `.env`. It is now empty, and Compose stops with an error until you set it. If you already run the stack, keep the values that you use now.

## Links

- [NextExplorer documentation and source code](https://github.com/nxzai/NextExplorer)
