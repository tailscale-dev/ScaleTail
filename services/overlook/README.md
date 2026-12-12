# Overlook

[Overlook](https://github.com/bnlqn/overlook) puts your whole homelab on one page: what is wrong, how each area is, and what it did today and this week. It reads the tools you already run, such as Gatus, Proxmox VE, AdGuard Home, and Immich, and changes nothing.

This stack runs Overlook with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md). Overlook has no login: anyone who can open the page sees all of it, and upstream advises keeping it on your LAN, behind your VPN, or behind a reverse proxy with its own login. It has no Tailscale support of its own, so the sidecar keeps the page on your Tailnet.

## At a glance

| Item          | Value                                                              |
| ------------- | ------------------------------------------------------------------ |
| Web interface | `https://overlook.<tailnet>.ts.net`                                |
| Service port  | `8080`                                                             |
| Image         | `ghcr.io/bnlqn/overlook:0.9`                                       |
| Data          | `./overlook-data/config/` (`overlook.yaml` and the keys in `.env`) |

## Before you start

- **Create the config folder.** Run `mkdir -p overlook-data/config` before the first start. Otherwise Docker creates the folder as `root`, and you need `sudo` to save the config files in it.

## Deviations from the standard setup

- **Read-only config folder.** Compose mounts `./overlook-data/config` read-only at `/etc/overlook`. Overlook keeps no data: it reads every source when the page asks.
- **Locked-down container.** As upstream recommends, the `application` container has a read-only root file system (`read_only: true`), drops all Linux capabilities (`cap_drop: [ALL]`), and cannot gain new privileges (`no-new-privileges`).
- **No health check.** The image contains only the `/overlook` binary, with no shell, HTTP client, or health command, so the stack defines no health check for the `application` container.
- **Runs as uid 65532.** The files in `./overlook-data/config` must be readable by that user. New files are readable by others by default.

## First run

1. Open the web interface. Without a config, Overlook shows its setup page and asks for a code.
2. Find the code in the log with `docker compose logs application`. It is the value after `code=` on the line `no config, so the page is the setup page until there is one, and asks for this code`. Overlook makes a new code each time it starts.
3. Pick the tools that your homelab runs, give each its address and key, and try it.
4. Download the two files that the setup page puts together, `overlook.yaml` and `.env`, and save both in `./overlook-data/config`. Browsers save `.env` as `env`, so rename it to `.env`.
5. Run `docker compose restart application`. The setup page turns into the overview.

## Configuration

- **Keys.** Overlook reads the keys of its sources from `./overlook-data/config/.env`, not from the `.env` of this stack. To keep that file from other users on the host, run `sudo chown 65532 overlook-data/config/.env && sudo chmod 600 overlook-data/config/.env`.
- **Change the config.** Overlook reads `overlook.yaml` only at start, so run `docker compose restart application` after each change. A config with an error, such as an unknown key, stops Overlook, and the container restarts in a loop. The log names the problem: check it with `docker compose logs application`. See [Configuring](https://github.com/bnlqn/overlook#configuring) and [`overlook.example.yaml`](https://github.com/bnlqn/overlook/blob/main/overlook.example.yaml).
- **Sources on your Tailnet.** Overlook reaches other Tailnet devices by their Tailscale IP address, such as `http://100.64.0.1:8080`. To use MagicDNS names instead, such as the HTTPS address of another ScaleTail stack, uncomment `TS_ACCEPT_DNS=true` in `compose.yaml`. It replaces Docker's DNS, which this stack does not need, because it has no other containers to reach by name. See the [DNS section of the standard setup](../../documentation/standard-setup.md#dns). Your Tailnet policy must allow the connection.
- **Agents through MCP.** With `mcp: true` in `overlook.yaml`, Overlook answers the Model Context Protocol at `https://overlook.<tailnet>.ts.net/mcp`, without a login, like the page. See [Agents, through MCP](https://github.com/bnlqn/overlook#agents-through-mcp).

## Links

- [Overlook documentation](https://github.com/bnlqn/overlook#quick-start)
- [Overlook source code](https://github.com/bnlqn/overlook)
- [Overlook demo](https://bnlqn.github.io/overlook/)
