# Tailscale Subnet Router

A Tailscale [subnet router](https://tailscale.com/docs/features/subnet-routers) gives your Tailnet access to a local network whose devices cannot run Tailscale.

This stack runs only the Tailscale container from [the standard setup](../../documentation/standard-setup.md), configured as a subnet router.

## At a glance

| Item           | Value                     |
| -------------- | ------------------------- |
| Web interface  | None                      |
| Tailnet device | `tailscale-subnet-router` |
| Image          | `tailscale/tailscale`     |
| Data           | `./ts/state`              |

## Before you start

Set `SUBNET_ROUTES` in `.env` to the networks that the router should offer, as a comma-separated list. The default `10.1.234.0/24` is an example.

## Deviations from the standard setup

- **No application container.** The stack has no `application` service, no Tailscale Serve configuration, and no `./config` folder.
- **Advertised routes.** `TS_ROUTES` passes the value of `SUBNET_ROUTES` to Tailscale, which offers these routes to your Tailnet.
- **IP forwarding.** The `sysctls` block enables IPv4 and IPv6 forwarding in the container, which a subnet router on Linux requires.
- **Bridge network.** The container uses `network_mode: bridge`, so it reaches the local network through the Docker host.
- **DNS server.** The `dns` block is active and uses `DNS_SERVER` from `.env`.

## First run

1. In the Tailscale admin console, open the **Machines** page and select the `tailscale-subnet-router` device.
2. In the **Subnets** section, select **Edit**. Under **Subnet routes**, select the routes to approve and select **Save**.
3. Linux devices do not use subnet routes by default. Run `sudo tailscale set --accept-routes` on each Linux device that should use them.

## Upgrading

This stack moved from `services/tailscale-subnet-router-node` to `services/tailscale-subnet-router`, and the default `SERVICE` changed from `subnet-router` to `tailscale-subnet-router`. To keep your device, its address, and your data, keep `SERVICE=subnet-router` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [Tailscale subnet routers](https://tailscale.com/docs/features/subnet-routers)
- [Tailscale in Docker](https://tailscale.com/kb/1282/docker)
- [Tailscale source code](https://github.com/tailscale/tailscale)
