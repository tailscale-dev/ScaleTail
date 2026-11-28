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

Set `LUBELOGGER_DOMAIN` in `.env` to the name of the device on your Tailnet, `lubelogger.<tailnet>.ts.net`.

## Deviations from the standard setup

- **The container reads the whole `.env` file.** The `application` container loads `.env` through `env_file`. Every variable in that file is therefore present in its environment, except `TS_AUTHKEY`. `compose.yaml` sets it to an empty value for it, because only the `tailscale` container uses the auth key.
- **Language settings.** `LC_ALL` and `LANG` in `.env` set the locale, which LubeLogger uses for dates and numbers.

## First run

Open the web interface. LubeLogger has no login by default, so everyone who can reach the device on your Tailnet can see and change your data. To require a login, enable authentication in the settings of LubeLogger.

## Upgrading

This stack moved from `services/lube-logger` to `services/lubelogger`. `SERVICE` stays `lubelogger`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [LubeLogger documentation](https://docs.lubelogger.com/)
- [LubeLogger source code](https://github.com/hargata/lubelog)
