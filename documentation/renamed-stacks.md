# Renamed stacks

ScaleTail writes the name of each stack as its makers write it. The folder of the stack and the default value of `SERVICE` are that name in lowercase, with hyphens between the words, such as `pi-hole` for Pi-hole. These stacks got a new folder, a new default `SERVICE`, or both:

| Previous folder                         | New folder                         | Previous `SERVICE`   | New `SERVICE`             |
| --------------------------------------- | ---------------------------------- | -------------------- | ------------------------- |
| `services/adguardhome`                  | `services/adguard-home`            | `adguardhome`        | `adguard-home`            |
| Unchanged                               | `services/artisttrackarr`          | `artist-trackarr`    | `artisttrackarr`          |
| `services/changedetection`              | `services/changedetection-io`      | `changedetection`    | `changedetection-io`      |
| `services/cleanslate`                   | `services/clean-slate`             | `cleanslate`         | `clean-slate`             |
| `services/filebrowser`                  | `services/file-browser`            | `filebrowser`        | `file-browser`            |
| `services/grampsweb`                    | `services/gramps-web`              | `grampsweb`          | `gramps-web`              |
| `services/hytale`                       | `services/hytale-server`           | `hytale`             | `hytale-server`           |
| `services/invoiceninja`                 | `services/invoice-ninja`           | `invoiceninja`       | `invoice-ninja`           |
| `services/joplin`                       | `services/joplin-server`           | `joplin`             | `joplin-server`           |
| `services/kasm`                         | `services/kasm-workspaces`         | `kasm`               | `kasm-workspaces`         |
| `services/lube-logger`                  | `services/lubelogger`              | `lubelogger`         | Unchanged                 |
| `services/minecraft`                    | `services/minecraft-server`        | `minecraft`          | `minecraft-server`        |
| `services/miniqr`                       | `services/mini-qr`                 | `mini-qr`            | Unchanged                 |
| `services/picard`                       | `services/musicbrainz-picard`      | `picard`             | `musicbrainz-picard`      |
| `services/newwallpaperwhodis`           | `services/new-wallpaper-who-dis`   | `newwallpaperwhodis` | `new-wallpaper-who-dis`   |
| `services/next-explorer`                | `services/nextexplorer`            | `file-explorer`      | `nextexplorer`            |
| `services/nodered`                      | `services/node-red`                | `nodered`            | `node-red`                |
| `services/paperless`                    | `services/paperless-ngx`           | `paperless`          | `paperless-ngx`           |
| `services/pihole`                       | `services/pi-hole`                 | `pihole`             | `pi-hole`                 |
| `services/semaphore`                    | `services/semaphore-ui`            | `semaphore`          | `semaphore-ui`            |
| `services/stirlingpdf`                  | `services/stirling-pdf`            | `stirlingpdf`        | `stirling-pdf`            |
| `services/swingmx`                      | `services/swing-music`             | `swingmusic`         | `swing-music`             |
| `services/tailscale-app-connector-node` | `services/tailscale-app-connector` | `app-connector`      | `tailscale-app-connector` |
| Unchanged                               | `services/tailscale-exit-node`     | `exit-node`          | `tailscale-exit-node`     |
| `services/tailscale-subnet-router-node` | `services/tailscale-subnet-router` | `subnet-router`      | `tailscale-subnet-router` |
| `services/tandoor`                      | `services/tandoor-recipes`         | `tandoor`            | `tandoor-recipes`         |
| `services/technitium`                   | `services/technitium-dns-server`   | `technitium`         | `technitium-dns-server`   |
| `services/cozy`                         | `services/twake-workplace`         | `cozy`               | `twakeworkplace`          |

## What a new `SERVICE` changes

`SERVICE` names the Tailnet device and its address, `https://<SERVICE>.<tailnet>.ts.net`, the containers, and the data folder `./<SERVICE>-data`. With a new value, the stack starts as a new device, at a new address, with an empty data folder.

To keep your device, its address, and your data, keep the previous value of `SERVICE` in your `.env`.

## You run the stack from a copy

Nothing changes for a copy outside the clone, as described in [Run the stack from a copy](manage-stacks.md#run-the-stack-from-a-copy). Compare your copy with the files in the new folder, and keep the previous `SERVICE` in your `.env`.

## You run the stack in the clone

Replace `<previous>` and `<new>` with the folders from the table.

1. Stop the stack in the previous folder:

   ```sh
   cd services/<previous>
   docker compose down
   cd ../..
   ```

2. Update the clone as described in [Update a stack](manage-stacks.md#update-a-stack). Git moves the tracked files to the new folder and applies your changes to `.env` there. When `git stash pop` reports a conflict in `.env`, keep your values, including the previous `SERVICE`.

3. Move the files that Git does not track, such as `./ts/state`, `./config`, and the data folder, to the new folder. The containers created some of them as `root`, so use `sudo`:

   ```sh
   sudo find services/<previous> -mindepth 1 -maxdepth 1 -exec mv -t services/<new> {} +
   sudo rmdir services/<previous>
   ```

4. Check that `SERVICE` in `services/<new>/.env` has the previous value, then start the stack:

   ```sh
   cd services/<new>
   docker compose up -d
   ```
