# Node-RED

[Node-RED](https://nodered.org/) is a low-code, flow-based tool for event-driven applications.

This stack runs Node-RED with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                               |
| ------------- | ------------------------------------------------------------------- |
| Web interface | `https://node-red.<tailnet>.ts.net`                                 |
| Service port  | `1880`                                                              |
| Image         | `nodered/node-red`                                                  |
| Data          | `./node-red-data/app/config` (flows, settings, and installed nodes) |

## Before you start

Create the data folder yourself and make user `1000` its owner. Docker creates missing folders as user `root`. The Node-RED image runs as user and group `1000`, and it then exits with `EACCES` when it copies `settings.js` into `/data`.

```bash
mkdir -p node-red-data/app/config
sudo chown -R 1000:1000 node-red-data
```

## Deviations from the standard setup

None.

## First run

Open the web interface. The flow editor has no login by default, so everyone who can reach the device on your Tailnet can change your flows. See [Securing Node-RED](https://nodered.org/docs/user-guide/runtime/securing-node-red) to add one.

## Upgrading

This stack moved from `services/nodered` to `services/node-red`, and the default `SERVICE` changed from `nodered` to `node-red`. To keep your device, its address, and your data, keep `SERVICE=nodered` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

## Links

- [Node-RED documentation](https://nodered.org/docs/)
- [Node-RED in Docker](https://nodered.org/docs/getting-started/docker)
- [Node-RED source code](https://github.com/node-red/node-red)
