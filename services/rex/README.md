# rex

[rex](https://rex.debridmediamanager.com/) is an unofficial server for Plex apps that streams media from addons and other sources. Use a [separate account](#before-you-start) to claim rex because it registers as a Plex server with plex.tv and Plex could take action against that account.

This stack runs rex with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                             |
| ------------- | ----------------------------------------------------------------- |
| Web interface | None. Open rex in a Plex app or at <https://app.plex.tv>          |
| API           | `https://rex.<tailnet>.ts.net`                                    |
| Service port  | `32400`                                                           |
| Image         | `ghcr.io/debridmediamanager/rex:0.7.0`                            |
| Data          | `./rex-data/config` (library database, Plex claim)                |
|               | `./rex-data/addons` (addons and their settings)                   |

## Before you start

- **Tailnet name.** Set `TAILNET_NAME` in `.env` to your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. You can find it on the [DNS page](https://console.tailscale.com/admin/dns) of the admin console. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, which the Plex apps get from plex.tv. Compose stops with an error until it is set.
- **Plex account.** Create a free Plex account just for rex. Keep your usual account for watching.
- **Claim code.** Signed in as that account, copy a code from <https://www.plex.tv/claim>, set `REX_CLAIM` in `.env` to it, and start the stack within five minutes. Without a claim, no Plex app can use rex.

## Deviations from the standard setup

- **Extra container.** `app-rex-addons` feeds rex public domain films from the Internet Archive, so it has a library after the first start. rex has no files of its own.
- **Address for the apps.** `--announce-url` gives plex.tv rex's Tailnet address, and `REX_DIRECT_URL=off` turns off rex's public address. Only devices on your Tailnet can play.

## First run

1. Run `docker logs app-rex` and look for `CLAIMED`. When the code was too old, copy a new one into `REX_CLAIM` and run `docker compose up -d` again. rex sends each code once, so a used code can stay in `.env`.
2. At <https://app.plex.tv>, signed in as the account made for rex, open Settings, then Manage Library Access, and share every library with the account you watch with. Accept the invite as that account.
3. Open a Plex app on a device in your Tailnet. The first films appear about ten minutes after the start.

## Troubleshooting

**Plex apps cannot connect.** rex announces `https://<SERVICE>.<TAILNET_NAME>.ts.net:443` to plex.tv. Check the device name on the [Machines page](https://login.tailscale.com/admin/machines). If an older device still holds the name `rex`, Tailscale may have named this one `rex-1`. Confirm which device is obsolete, rename it to free up the name, then rename the current device to match `SERVICE` in `.env`. Run `docker compose restart` and try connecting again.

## Upgrading

### Address in `.env`

`TAILNET_NAME` in `.env` replaces `TAILNET_DOMAIN`. Compose stops with an error until you set it. Use the value of your current `TAILNET_DOMAIN` without `.ts.net`, and delete that line. The address of rex does not change.

## Links

- [rex guides](https://notes.debridmediamanager.com/rex/)
- [rex source code](https://github.com/debridmediamanager/rex) (free for noncommercial use)
- [rex-addons source code](https://github.com/debridmediamanager/rex-addons)
