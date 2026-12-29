# LubeLogger

[LubeLogger](https://lubelogger.com/) tracks vehicle maintenance and fuel use.

This stack runs LubeLogger with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                          |
| ------------- | -------------------------------------------------------------- |
| Web interface | `https://lubelogger.<tailnet>.ts.net`                          |
| Service port  | `8080`                                                         |
| Image         | `ghcr.io/hargata/lubelogger:latest`                                   |
| Data          | `./lubelogger-data/data` (database and documents)              |
|               | `./lubelogger-data/keys` (keys that protect the login cookies) |

## Before you start

Set this value in `.env`. Compose stops with an error if it is empty.

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `LUBELOGGER_DOMAIN`.

## Deviations from the standard setup

- **The container reads the whole `.env` file.** The `application` container loads `.env` through `env_file`. Every variable in that file is therefore present in its environment, except `TS_AUTHKEY`. `compose.yaml` sets it to an empty value for it, because only the `tailscale` container uses the auth key.
- **Public address.** `compose.yaml` builds `LUBELOGGER_DOMAIN` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. LubeLogger uses this address for the links in its emails and notifications.
- **Language settings.** `LC_ALL` and `LANG` in `.env` set the locale, which LubeLogger uses for dates and numbers.

## First run

Open the web interface. LubeLogger has no login by default, so everyone who can reach the device on your Tailnet can see and change your data. To require a login, enable authentication in the settings of LubeLogger.

## Upgrading

### Address in `.env`

`compose.yaml` now builds `LUBELOGGER_DOMAIN` from `SERVICE` and the new variable `TAILNET_NAME`, and ignores `LUBELOGGER_DOMAIN` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `LUBELOGGER_DOMAIN`.

The address now starts with `https://`. The sample value had only the name, so the links in emails and notifications did not work.

If your current name is not `<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, set the full address in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  application:
    environment:
      - LUBELOGGER_DOMAIN=https://lubelogger.example.com
```

### New folder name

This stack moved from `services/lube-logger` to `services/lubelogger`. `SERVICE` stays `lubelogger`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [LubeLogger documentation](https://docs.lubelogger.com/)
- [LubeLogger source code](https://github.com/hargata/lubelog)
