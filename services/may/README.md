# May

[May](https://github.com/dannymcc/may) tracks fuel, EV charging, expenses, and maintenance for your vehicles, and shows what each vehicle costs to run and when it is due for a service.

This stack runs May with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                              |
| ------------- | -------------------------------------------------- |
| Web interface | `https://may.<tailnet>.ts.net`                     |
| Service port  | `5050`                                             |
| Image         | `ghcr.io/dannymcc/may:latest`                      |
| Data          | `./may-data/` (database, uploads, and session key) |

## Before you start

- **User and group.** May runs as `PUID` and `PGID` from `.env`, both `1000` by default, and sets the owner of `./may-data/` to them. Change them when another user on the host must own the data.

## Deviations from the standard setup

None.

## First run

1. Run `docker compose logs application` to find the password of the `admin` account. May generates it and prints it only at the first start, under `SECURITY NOTICE`.
2. Open the web interface and sign in as `admin` with that password.
3. Open **Settings → Account & Security** and set your own password. The log with the generated password is gone after you recreate the container.
4. On the same page, turn off **Allow Registration** if you do not want other people to create an account. It is on by default, for everyone who can open the web interface.
5. Add your first vehicle, or import your records under **Settings → Import / Export**.

## Troubleshooting

- **Notifications to another Tailnet device fail.** May sends ntfy and webhook notifications only to public addresses. `ALLOW_SELFHOSTED_WEBHOOK=1` adds private addresses such as `192.168.1.10`, but not the `100.x.y.z` addresses of your Tailnet, so May cannot reach an ntfy server that is only on your Tailnet. Use a public ntfy server, or the LAN address of your own server with that variable under `environment` in `compose.yaml`. The variable lets every account in May send requests into your LAN: see [Notification destinations](https://github.com/dannymcc/may/blob/main/SECURITY.md#notification-destinations).

## Links

- [May user guide](https://github.com/dannymcc/may/blob/main/docs/guide.md), with all [environment variables](https://github.com/dannymcc/may/blob/main/docs/guide.md#environment-variables)
- [May source code](https://github.com/dannymcc/may)
