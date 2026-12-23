# Technitium DNS Server

[Technitium DNS Server](https://technitium.com/dns/) is an authoritative and recursive DNS server with ad blocking and your own zones.

This stack runs Technitium DNS Server with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                                                                 |
| ------------- | ----------------------------------------------------------------------------------------------------- |
| Web interface | `https://technitium-dns-server.<tailnet>.ts.net`                                                      |
| Service port  | `5380`                                                                                                |
| DNS           | Port `53` (TCP and UDP) on the Tailscale IP address of `technitium-dns-server` and on the Docker host |
| Image         | `technitium/dns-server`                                                                               |
| Data          | `./technitium-dns-server-data/app/config` (settings, zones, logs, and statistics)                     |

## Before you start

- **Set the administrator password.** Set `ADMIN_PASSWORD` in `.env`. It is empty, and Compose stops with an error until you set it. Technitium reads it only at the first start.
- **Free port 53.** The stack publishes port `53` on the Docker host. On a host that runs `systemd-resolved`, this port is in use. See [Free up port 53 on the Docker host](../../documentation/free-up-port-53.md).
- **Choose the forwarders.** `DNS_SERVER1` and `DNS_SERVER2` in `.env` set the DNS servers that Technitium forwards to.

## Deviations from the standard setup

- **Published host ports.** The `ports` block is active. It publishes the web interface on port `5380`, DNS on port `53`, DNS-over-TLS and DNS-over-QUIC on port `853`, and DNS-over-HTTPS on port `443` of the Docker host. Devices in your local network can therefore reach Technitium without Tailscale. The web interface on port `5380` uses plain HTTP, so anyone on your local network can reach its login page and the password travels unencrypted. If you only use the web interface through Tailscale, remove the `5380:5380/tcp` line from `compose.yaml`. Remove the other lines that you do not need.
- **Settings through environment variables.** `compose.yaml` sets the server name, recursion, and forwarders. Technitium reads these variables only at the first start, when it has no configuration yet.

## First run

1. Open the web interface and log in with username `admin` and the password from `ADMIN_PASSWORD`.
2. Point your devices or your router at the IP address of the Docker host as DNS server.

## Configuration

### Use Technitium as the DNS server of your Tailnet

In the Tailscale admin console, open the **DNS** page. Add the Tailscale IP address of the `technitium-dns-server` device as a custom nameserver and enable **Override DNS servers**.

## Upgrading

### New folder name

This stack moved from `services/technitium` to `services/technitium-dns-server`, and the default `SERVICE` changed from `technitium` to `technitium-dns-server`. To keep your device, its address, and your data, keep `SERVICE=technitium` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

### Data folder

Earlier versions of this stack mounted the data folder at `/config`, which Technitium does not use. Technitium kept its settings and zones inside the container, and they were lost when the container was recreated. The stack now mounts the folder at `/etc/dns`.

If you run an earlier version, copy your settings to the host before you start the new version. Otherwise Technitium starts without them.

1. Stop Technitium, so that it writes all changes to disk:

   ```bash
   docker compose stop application
   ```

2. Copy the settings from the container to the data folder. Docker created this folder as user `root`, so the command needs `sudo`. An earlier version has `SERVICE=technitium`, so the container is `app-technitium` and the data folder `./technitium-data`:

   ```bash
   sudo docker cp app-technitium:/etc/dns/. ./technitium-data/app/config/
   ```

3. Start the stack with the updated `compose.yaml`:

   ```bash
   docker compose up -d
   ```

Earlier versions of this stack had a sample value for `ADMIN_PASSWORD` in `.env`. It is now empty, and Compose stops with an error until you set it. If you already run the stack, keep the values that you use now. Technitium reads `ADMIN_PASSWORD` only at the first start, so a new value does not change an existing account. If you still log in with the password `ChangeME`, change the password in the web interface.

### Recursion

Earlier versions of this stack answered DNS queries for every client that can reach port `53`. On a Docker host with a public IP address, that makes Technitium an open resolver, which attackers use to flood others. New installations answer only private networks and your Tailnet. Technitium reads this setting only at the first start, so change an existing installation yourself: open **Settings > Recursion** and select **Allow Recursion Only For Private Networks**, the default of Technitium.

## Links

- [Technitium DNS Server help](https://technitium.com/dns/help.html)
- [Technitium DNS Server source code](https://github.com/TechnitiumSoftware/DnsServer)
- [Docker environment variables](https://github.com/TechnitiumSoftware/DnsServer/blob/master/DockerEnvironmentVariables.md)
