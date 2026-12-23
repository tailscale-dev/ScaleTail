# Valet

[Valet](https://askvalet.dev) is a homepage for your homelab that shows live data from your services, set up in one YAML file, with an optional AI assistant that can act on them after you approve.

Valet has no built-in Tailscale support, so this stack runs it with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                       |
| ------------- | ----------------------------------------------------------- |
| Web interface | `https://valet.<tailnet>.ts.net`                            |
| Service port  | `7575`                                                      |
| Image         | `ghcr.io/askvalet/valet:latest`                             |
| Data          | `./valet-data/config/` (`config.yaml`)                      |
|               | `./valet-data/data/` (accounts, history, and uploads)       |

## Before you start

Valet runs as the user `node` (uid `1000`) and must be able to write both data folders. Create them and give them to that user before the first start, from the service directory:

```sh
mkdir -p valet-data/config valet-data/data
sudo chown -R 1000:1000 valet-data
```

When Docker creates the folders instead, they belong to `root`. The container still reports healthy, but Valet runs a starter configuration from memory and cannot keep accounts or settings. `docker exec app-valet node dist/server.js doctor` then reports both folders.

## Deviations from the standard setup

- **Address of the web interface.** Valet answers only to the host names in `allowedHosts` in `config.yaml`, besides `localhost` and IP addresses. Until you add the Tailnet name, as in [First run](#first-run), the web interface returns `421` with "Valet doesn't answer to ...". See [Allowed hosts](https://askvalet.dev/security/hosts/).
- **Hardening.** As in the [upstream Compose file](https://github.com/askvalet/valet/blob/master/docker-compose.example.yml), the application has a read-only file system with a `tmpfs` on `/tmp`, drops all capabilities, cannot gain new privileges, and is limited to 512 MB of memory.
- **No `env_file`.** The upstream Compose file loads `.env` into the container, for the secrets that `config.yaml` refers to as `${NAME}`. This stack passes only `TZ`, so that the container does not get `TS_AUTHKEY`. Add your integration secrets as in [Configuration](#configuration).
- **No Docker socket proxy.** The upstream Compose file has an optional, commented-out socket proxy for the [Docker integration](https://askvalet.dev/integrations/docker/). This stack leaves it out.

## First run

1. Open `./valet-data/config/config.yaml`, which Valet writes on the first start. The file belongs to uid `1000` and only that user can read it, so use `sudo` if your user has another uid.

2. Add the Tailnet name of the device, and turn on sign-in:

   ```yaml
   allowedHosts: [valet.<tailnet>.ts.net]
   auth: { mode: local }
   ```

   Without sign-in, Valet is read-only: it shows everything, but has no buttons, and the assistant cannot change anything.

3. Restart the application, because Valet reads `auth` only at startup:

   ```sh
   docker compose restart application
   ```

4. Find the one-time setup code in the log, open the web interface, and create the first account with it:

   ```sh
   docker logs app-valet
   ```

   You can also create the account from the command line: `docker exec -it app-valet node dist/server.js user add <name>`. Then run `docker compose restart application`, because Valet reads the accounts only at startup. Until then, the new account cannot sign in.

Then add your services to `config.yaml`, as in [Your first config](https://askvalet.dev/start/first-config/). Valet applies changes to the file as soon as you save it.

## Configuration

- **Secrets for integrations.** `config.yaml` refers to API keys as `${NAME}`. Pass each one to the application in a `compose.override.yaml`, as in [Keep your changes in an override file](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file), and set its value in `.env`:

  ```yaml
  services:
    application:
      environment:
        - SONARR_KEY=${SONARR_KEY}
  ```

  See [Secrets](https://askvalet.dev/security/secrets/) for Docker secrets and the other sources that Valet supports.

- **Services on other Tailnet devices.** The container uses Docker's DNS, so it cannot resolve MagicDNS names such as `sonarr.<tailnet>.ts.net`. To reach a service that runs as its own Tailnet device, such as another ScaleTail stack, see the [DNS section of the standard setup](../../documentation/standard-setup.md#dns).

- **Other sign-in modes.** Valet also supports OpenID Connect and a sign-in proxy. `auth: { mode: none, trustNetwork: true }` turns on the controls without sign-in, for everyone who can reach the page. Use it only while the `ports` block stays commented out, so that only your Tailnet can reach Valet. See [Sign-in and network safety](https://askvalet.dev/start/sign-in/).

- **LAN access.** The optional `ports` block publishes the web interface on port `7575` of the Docker host, over plain HTTP. Valet answers to IP addresses without `allowedHosts`. Add a host name on your network, such as `server.lan`, to `allowedHosts` as well. Browsers do not send the secure session cookie of Valet over plain HTTP, so sign-in there needs `auth.secureCookie: false`.

## Links

- [Valet documentation](https://askvalet.dev)
- [Valet installation guide](https://askvalet.dev/start/install/)
- [Valet source code](https://github.com/askvalet/valet)
