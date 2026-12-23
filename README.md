<h1 align="center">
  <img src="images/ScaleTail-banner.gif" alt="ScaleTail" width="100%">
</h1>

<p align="center">
  <b>Self-hosted apps on your tailnet, each with its own name and HTTPS address.</b><br>
  160+ ready-to-run Docker Compose stacks with a Tailscale sidecar.
</p>

<p align="center">
  <a href="#star-history"><img src="https://img.shields.io/github/stars/tailscale-dev/ScaleTail?style=flat&labelColor=0b1f3a&color=0ea5c6" alt="GitHub stars"></a>
  <a href="https://github.com/tailscale-dev/ScaleTail/commits/main"><img src="https://img.shields.io/github/last-commit/tailscale-dev/ScaleTail?labelColor=0b1f3a&color=0ea5c6" alt="Last commit"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/tailscale-dev/ScaleTail?labelColor=0b1f3a&color=0ea5c6" alt="License"></a>
  <a href="https://discord.gg/tailscale"><img src="https://img.shields.io/badge/chat-Discord-0ea5c6?labelColor=0b1f3a&logo=discord&logoColor=white" alt="Chat on Discord"></a>
</p>

<p align="center">
  <a href="#quickstart">Quickstart</a> ·
  <a href="#services">Services</a> ·
  <a href="#manage-your-stacks">Manage your stacks</a> ·
  <a href="#documentation">Documentation</a> ·
  <a href="#get-help">Get help</a> ·
  <a href="#contributing">Contributing</a>
</p>

## Why ScaleTail

ScaleTail connects self-hosted apps to your [tailnet](https://tailscale.com/docs/concepts/tailnet), your private Tailscale network. Pick an app, paste in an auth key, and start it with [Docker Compose](https://docs.docker.com/compose).

- **Every app gets its own name.** Each one joins your tailnet as a separate device, so Vaultwarden lives at `https://vaultwarden.<tailnet>.ts.net` instead of an IP address and a port number.
- **HTTPS works by itself.** Tailscale gets the certificate for you. You do not need your own domain, a reverse proxy, or port forwarding on your router.
- **Private by default.** Only devices in your tailnet can open the app, unless its README says otherwise.
- **Plain files, one pattern.** A stack is a folder with a `compose.yaml`, an `.env`, and a README. They all start from the [same setup](documentation/standard-setup.md), so once you know one, you know the rest.

## How it works

Each stack runs a Tailscale container next to the app, called a sidecar, and the two share one network. [Tailscale Serve](https://tailscale.com/docs/features/tailscale-serve) in the sidecar receives requests from your tailnet and passes them to the app.

![Diagram with two paths into a ScaleTail stack. Path 1, Serve: a device in your tailnet opens https://<service>.<tailnet>.ts.net, and Serve in the Tailscale container forwards the request to the application at 127.0.0.1:80. Path 2, Funnel: a visitor on the internet reaches the same Serve through a Funnel relay server run by Tailscale, but only when AllowFunnel is true.](images/tailscale-serve-funnel.gif)

The second path, [Tailscale Funnel](https://tailscale.com/docs/features/tailscale-funnel), opens an app to the public internet. It is off by default. [Serve and Funnel](documentation/serve-and-funnel.md) explains both paths step by step.

## Quickstart

You need:

- A [Linux](https://grokipedia.com/page/Linux) host with [Docker Engine](https://docs.docker.com/engine/install/), [Git](https://git-scm.com/), and Docker Compose 2.23.1 or later. Check with `docker compose version`.
- [MagicDNS](https://tailscale.com/docs/features/magicdns) and [HTTPS certificates](https://tailscale.com/docs/how-to/set-up-https-certificates), both turned on for your tailnet on the [DNS](https://console.tailscale.com/admin/dns) page of the admin console. Without them, the `https://` address does not work.

This example starts Uptime Kuma. For another app, use its folder from [Services](#services) instead of `uptime-kuma`.

1. **Create an auth key** on the [Keys](https://console.tailscale.com/admin/settings/keys) page of the admin console.

   - Leave **Ephemeral** off. Otherwise, Tailscale removes the device 30 to 60 minutes after you stop the stack.
   - Turn on **Reusable** to use the key for more than one stack.
   - Turn on **Pre-approved** if your tailnet uses [device approval](https://tailscale.com/docs/features/access-control/device-management/device-approval).

2. **Get the stacks.**

   ```sh
   git clone https://github.com/tailscale-dev/ScaleTail.git
   cd ScaleTail/services/uptime-kuma
   ```

3. **Read the README of the app.** "Before you start" lists what the app needs besides these steps, such as a password to generate. If you skip a required value, Compose stops with an error such as `required variable DB_PASSWORD is missing a value`.

4. **Edit the settings.** Open the hidden file `.env`, for example with `nano .env`. Paste your auth key after `TS_AUTHKEY=`, and set any values that the app's README asks for.

5. **Start the stack.**

   ```sh
   docker compose up -d
   docker compose ps
   ```

   The app starts after the `tailscale` container reports `healthy`. If a container is not running, `docker compose logs` shows why.

6. **Open the app** from a device in your tailnet: `https://uptime-kuma.<tailnet>.ts.net`. Replace `<tailnet>.ts.net` with your [tailnet DNS name](https://tailscale.com/docs/concepts/tailnet-name), such as `tail1234.ts.net`.

   The first visit can take up to a minute, because Tailscale requests the certificate at that moment. Then follow "First run" in the app's README.

> [!TIP]
> The key of a new device expires after 180 days by default, and the app then goes offline. To prevent that, disable key expiry for the device on the [Machines](https://console.tailscale.com/admin/machines) page.

Good to know:

- The first part of the address is the value of `SERVICE` in `.env`. The full address is under "At a glance" in the app's README.
- Some stacks have no web interface. Their README says how to reach them.
- With HTTPS certificates turned on, device names appear in public [certificate transparency](https://grokipedia.com/page/Certificate_Transparency) logs.
- If you use [Arcane](services/arcane/README.md#scaletail-templates), you can create most stacks from its web interface, without a clone of this repository.

<a name="available-configurations"></a>

## Services

Click a category to open its list. **Details** leads to the stack and its README. For one list from A to Z, open the [services folder](services).

Is your app missing? [Request it](https://github.com/tailscale-dev/ScaleTail/issues/new/choose) or [add it yourself](CONTRIBUTING.md).

### Networking and security

<details>
<summary><b>17 services</b>, such as Pi-hole, Traefik, and Vaultwarden</summary>

| Service                          | Description                                                                             | Link                                             |
| -------------------------------- | --------------------------------------------------------------------------------------- | ------------------------------------------------ |
| **AdGuard Home**                 | DNS server that blocks ads and trackers on every device that uses it.                   | [Details](services/adguard-home)                 |
| **AdGuardHome sync**             | Tool that copies the configuration of one AdGuard Home instance to replicas.            | [Details](services/adguardhome-sync)             |
| **Caddy**                        | Web server and reverse proxy with automatic HTTPS.                                      | [Details](services/caddy)                        |
| **DDNS Updater**                 | Updater that keeps DNS records pointed at your current public IP address.               | [Details](services/ddns-updater)                 |
| **EdgeWatch**                    | Scanner that watches your internet-facing ports and alerts you when they change.        | [Details](services/edgewatch)                    |
| **FlareSolverr**                 | Proxy that solves Cloudflare and DDoS-GUARD challenges.                                 | [Details](services/flaresolverr)                 |
| **Nessus**                       | Vulnerability scanner from Tenable, with the limited free Nessus Essentials license.    | [Details](services/nessus)                       |
| **NetBox**                       | Network documentation tool for IP addresses, racks, devices, connections, and circuits. | [Details](services/netbox)                       |
| **Pi-hole**                      | DNS sinkhole that blocks ads and trackers for every device that uses it.                | [Details](services/pi-hole)                      |
| **Pocket ID**                    | OpenID Connect provider that signs users in to your services with passkeys.             | [Details](services/pocket-id)                    |
| **RustDesk Server**              | Your own ID and relay server for RustDesk clients, so they skip the public servers.     | [Details](services/rustdesk-server)              |
| **Tailscale App Connector**      | App connector that sends tailnet traffic for chosen domains through this host.          | [Details](services/tailscale-app-connector)      |
| **Tailscale Exit Node**          | Exit node that routes the internet traffic of other tailnet devices through this host.  | [Details](services/tailscale-exit-node)          |
| **Tailscale Subnet Router**      | Subnet router that gives your tailnet access to a local network.                        | [Details](services/tailscale-subnet-router)      |
| **Technitium DNS Server**        | Authoritative and recursive DNS server with ad blocking and your own zones.             | [Details](services/technitium-dns-server)        |
| **Traefik**                      | Reverse proxy and load balancer that routes requests to Docker containers by label.     | [Details](services/traefik)                      |
| **Vaultwarden**                  | Unofficial password manager server for the Bitwarden apps and extensions.               | [Details](services/vaultwarden)                  |

</details>

### Media and entertainment

<details>
<summary><b>34 services</b>, such as Immich, Jellyfin, and Plex</summary>

| Service            | Description                                                                                          | Link                               |
| ------------------ | ---------------------------------------------------------------------------------------------------- | ---------------------------------- |
| **ArtistTrackarr** | Tracker for new albums, EPs, singles, and compilations from Spotify.                                 | [Details](services/artisttrackarr) |
| **Audiobookshelf** | Server for audiobooks and podcasts, with playback progress synced across devices.                    | [Details](services/audiobookshelf) |
| **AudioMuse-AI**   | Tool that analyzes your music library and builds playlists for your media server.                    | [Details](services/audiomuse-ai)   |
| **Bazarr**         | Subtitle manager for movies and series in Radarr and Sonarr.                                         | [Details](services/bazarr)         |
| **BookLore**       | Book manager and browser reader, with Kobo and KOReader sync. In maintenance mode.                   | [Details](services/booklore)       |
| **Configarr**      | Tool that applies YAML settings and TRaSH Guides profiles to Radarr and Sonarr, then exits.          | [Details](services/configarr)      |
| **FreshRSS**       | RSS and Atom feed reader that uses SQLite, with no separate database server.                         | [Details](services/freshrss)       |
| **Fusion**         | Lightweight feed reader for RSS, Atom, and JSON feeds, with a Fever API.                             | [Details](services/fusion)         |
| **HolyArrs**       | Manager for shows, movies, and music, from requests and downloads to your library, in one app.       | [Details](services/holyarrs)       |
| **Hytale Server**  | Hytale game server in a community image, for players on your tailnet.                                | [Details](services/hytale-server)  |
| **ImageMaid**      | Cleaner that removes unused poster and background images from the Plex metadata folder.              | [Details](services/imagemaid)      |
| **Immich**         | Photo and video library that backs up mobile media, with search and sharing.                         | [Details](services/immich)         |
| **Jellyfin**       | Media server that organizes and streams your movies, series, and music.                              | [Details](services/jellyfin)       |
| **Kavita**         | Digital library for comics, manga, and books, with progress synced across devices.                   | [Details](services/kavita)         |
| **Kometa**         | Tool that builds collections, overlays, and playlists in Plex from a YAML file, on a schedule.       | [Details](services/kometa)         |
| **MeTube**         | Web UI for yt-dlp that downloads videos and audio from YouTube and other sites.                      | [Details](services/metube)         |
| **Minecraft Server** | Minecraft Java Edition server that players reach over your tailnet.                                  | [Details](services/minecraft-server) |
| **Miniflux**       | Minimalist feed reader for RSS, Atom, and JSON feeds, with a PostgreSQL database.                    | [Details](services/miniflux)       |
| **Navidrome**      | Music server that streams your collection to its web player and Subsonic-compatible apps.            | [Details](services/navidrome)      |
| **Plex**           | Media server that streams your movies, series, and music to Plex apps; needs a Plex account.         | [Details](services/plex)           |
| **Posterizarr**    | Poster, background, and title card generator for Plex, Jellyfin, and Emby libraries.                 | [Details](services/posterizarr)    |
| **Prowlarr**       | Indexer manager for Usenet and torrent trackers, used by apps such as Radarr and Sonarr.             | [Details](services/prowlarr)       |
| **qBittorrent**    | BitTorrent client with a web interface.                                                              | [Details](services/qbittorrent)    |
| **qui**            | Web interface for qBittorrent that manages several instances, with automations and cross-seed.       | [Details](services/qui)            |
| **Radarr**         | Movie manager that searches Usenet and BitTorrent and sorts files into your library.                 | [Details](services/radarr)         |
| **Recyclarr**      | Tool that applies TRaSH Guides quality profiles from a YAML file to Radarr and Sonarr on a schedule. | [Details](services/recyclarr)      |
| **rex**            | Unofficial server for Plex apps. Plex may take action against the account that claims rex.           | [Details](services/rex)            |
| **Seerr**          | Request manager for Plex, Jellyfin, and Emby that sends approved requests to Radarr and Sonarr.      | [Details](services/seerr)          |
| **Slink**          | Image hosting platform that shares uploads through links.                                            | [Details](services/slink)          |
| **Sonarr**         | Series manager that searches Usenet and BitTorrent for new episodes.                                 | [Details](services/sonarr)         |
| **Storyteller**    | Platform for reading ebooks with synced audiobook narration.                                         | [Details](services/storyteller)    |
| **Swing Music**    | Music player and streaming server for your local audio files.                                        | [Details](services/swing-music)    |
| **Tautulli**       | Monitoring tool for Plex Media Server, with viewing history, statistics, and notifications.          | [Details](services/tautulli)       |
| **zurg**           | Closed-source WebDAV server that shows a Real-Debrid library as a folder for Plex and Jellyfin.      | [Details](services/zurg)           |

</details>

### Productivity and collaboration

<details>
<summary><b>49 services</b>, such as Actual Budget, Paperless-ngx, and Syncthing</summary>

| Service           | Description                                                                                    | Link                              |
| ----------------- | ---------------------------------------------------------------------------------------------- | --------------------------------- |
| **Actual Budget** | Personal finance app for budgeting.                                                            | [Details](services/actual-budget) |
| **AFFiNE**        | Workspace for documents, whiteboards, and databases.                                           | [Details](services/affine)        |
| **Anchor**        | Note-taking app that works offline and syncs notes when you are back online.                   | [Details](services/anchor)        |
| **BentoPDF**      | PDF toolkit that works in your browser, without uploading files.                               | [Details](services/bentopdf)      |
| **ClipCascade**   | Server that syncs your clipboard across devices, with end-to-end encryption.                   | [Details](services/clipcascade)   |
| **copyparty**     | File server with resumable uploads, browser access, and WebDAV.                                | [Details](services/copyparty)     |
| **Docmost**       | Team wiki with real-time collaborative editing.                                                | [Details](services/docmost)       |
| **Donetick**      | Task and chore manager for households and small groups.                                        | [Details](services/donetick)      |
| **DumbDo**        | To-do list app that keeps its lists in one file, with no database.                             | [Details](services/dumbdo)        |
| **Eigenfocus**    | Project and task manager with boards, time tracking, and focus tools.                          | [Details](services/eigenfocus)    |
| **EspoCRM**       | Customer relationship manager for contacts, companies, and sales opportunities.                | [Details](services/espocrm)       |
| **Excalidraw**    | Virtual whiteboard for sketching diagrams in a hand-drawn style.                               | [Details](services/excalidraw)    |
| **flatnotes**     | Note-taking app that stores notes as plain Markdown files, with no database.                   | [Details](services/flatnotes)     |
| **Formbricks**    | Survey and feedback platform for websites, apps, and links.                                    | [Details](services/formbricks)    |
| **Ghost**         | Publishing platform for blogs and newsletters.                                                 | [Details](services/ghost)         |
| **Gokapi**        | File sharing server with links that expire after a number of downloads or days.                | [Details](services/gokapi)        |
| **Gramps Web**    | Genealogy web app for browsing and editing family trees together.                              | [Details](services/gramps-web)    |
| **Invoice Ninja** | Invoicing app for quotes, invoices, expenses, and payments.                                    | [Details](services/invoice-ninja) |
| **Isley**         | Cannabis grow journal for plants, watering, feeding, harvests, and sensors.                    | [Details](services/isley)         |
| **Joplin Server** | Sync server for the Joplin note-taking apps, for personal non-commercial use.                  | [Details](services/joplin-server) |
| **Kaneo**         | Open-source project tracker with boards and tasks, an alternative to Trello and Linear.        | [Details](services/kaneo)         |
| **Karakeep**      | Bookmark manager that archives links, notes, and images, with full-text search and AI tagging. | [Details](services/karakeep)      |
| **LanguageTool**  | Grammar and spelling checker server for browser extensions, with no web interface.             | [Details](services/languagetool)  |
| **linkding**      | Bookmark manager to save, tag, and search links.                                               | [Details](services/linkding)      |
| **Mail-Archiver** | Archives incoming mail and makes it searchable from the browser.                               | [Details](services/mail-archiver) |
| **Mattermost**    | Team chat platform with channels, direct messages, and integrations.                           | [Details](services/mattermost)    |
| **Memos**         | Note-taking app for short Markdown notes, shown on a timeline.                                 | [Details](services/memos)         |
| **Nanote**        | Note-taking app that stores notes as Markdown files in folders.                                | [Details](services/nanote)        |
| **NextExplorer**  | Web file manager for one folder on your server.                                                | [Details](services/nextexplorer)  |
| **Open Notebook** | Alternative to NotebookLM for chatting with your sources using AI.                             | [Details](services/open-notebook) |
| **Open WebUI**    | Chat interface for AI models, through Ollama or OpenAI-compatible APIs.                        | [Details](services/open-webui)    |
| **OpenClaw**      | Personal AI assistant that connects agents to your chat apps.                                  | [Details](services/openclaw)      |
| **OpenCloud**     | File sync and sharing platform with desktop and mobile clients.                                | [Details](services/opencloud)     |
| **Outline**       | Team wiki and knowledge base with real-time collaborative editing.                             | [Details](services/outline)       |
| **OxiCloud**      | Self-hosted cloud for files, calendars, and contacts, with WebDAV, CalDAV, and CardDAV.        | [Details](services/oxicloud)      |
| **Paperless-ngx** | Document management system that turns scans and files into a searchable archive.               | [Details](services/paperless-ngx) |
| **PDF Anvil**     | PDF toolbox that runs in your browser. The container serves only static files.                 | [Details](services/pdf-anvil)     |
| **Radicale**      | CalDAV and CardDAV server that syncs calendars, to-do lists, and contacts.                     | [Details](services/radicale)      |
| **Resilio Sync**  | Peer-to-peer tool that syncs folders between your devices, without a central server.           | [Details](services/resilio-sync)  |
| **Seafile**       | File sync and sharing platform that stores files in libraries.                                 | [Details](services/seafile)       |
| **Stirling PDF**  | PDF toolbox that runs on the server. The free plan covers five users.                          | [Details](services/stirling-pdf)  |
| **SubTrackr**     | Subscription tracker that shows monthly and yearly costs and when each one renews.             | [Details](services/subtrackr)     |
| **Sure**          | Fork of the archived Maybe finance app, for tracking accounts, investments, and net worth.     | [Details](services/sure)          |
| **Syncthing**     | Peer-to-peer tool that keeps folders in sync between your devices.                             | [Details](services/syncthing)     |
| **Twake Workplace** | Personal cloud, formerly Cozy, for files, photos, notes, and contacts.                         | [Details](services/twake-workplace) |
| **Vikunja**       | To-do and project app with lists, boards, and Gantt charts.                                    | [Details](services/vikunja)       |
| **Wallabag**      | Read-it-later app that saves web pages as articles.                                            | [Details](services/wallabag)      |
| **Wallos**        | Subscription tracker with payment reminders and budgets.                                       | [Details](services/wallos)        |
| **XWiki**         | Wiki for documentation and knowledge management.                                               | [Details](services/xwiki)         |

</details>

### Dashboards and visualization

<details>
<summary><b>10 services</b>, such as Glance, Homarr, and Homepage</summary>

| Service                | Description                                                                                 | Link                                   |
| ---------------------- | ------------------------------------------------------------------------------------------- | -------------------------------------- |
| **DashLit**            | Dashboard for links and services, with accounts, private dashboards, and status checks.     | [Details](services/dashlit)            |
| **Dashy**              | Dashboard with status checks, widgets, and an editor in the web interface.                  | [Details](services/dashy)              |
| **Glance**             | Dashboard that puts feeds, such as RSS, weather, and markets, on one page.                  | [Details](services/glance)             |
| **Homarr**             | Dashboard with user accounts that shows live data from the apps you connect.                | [Details](services/homarr)             |
| **Homeland**           | Dashboard set up in YAML, with status checks, Docker discovery, and host metrics.           | [Details](services/homeland)           |
| **Homepage**           | Dashboard that you set up in YAML files, with bookmarks and live data from apps and Docker. | [Details](services/homepage)           |
| **Homer**              | Static start page for your services, set up in one YAML file.                               | [Details](services/homer)              |
| **New Wallpaper Who Dis** | Wallpaper server that rotates your collection on browsers, tablets, TVs, and dashboards.    | [Details](services/new-wallpaper-who-dis) |
| **Overlook**           | Read-only page of your homelab's problems, state, and chores, read from the tools you run.  | [Details](services/overlook)           |
| **Valet**              | Dashboard for your homelab with live data from apps and an optional AI assistant.           | [Details](services/valet)              |

</details>

### Development tools

<details>
<summary><b>17 services</b>, such as Forgejo, Ollama, and Portainer</summary>

| Service          | Description                                                                             | Link                          |
| ---------------- | --------------------------------------------------------------------------------------- | ----------------------------- |
| **Arcane**       | Web UI to manage Docker containers, images, networks, volumes, and Compose projects.    | [Details](services/arcane)    |
| **Arcane Agent** | Agent that lets an Arcane manager manage Docker on another host.                        | [Details](services/arcane-agent) |
| **Coder**        | Platform for development environments and AI coding agents, from Terraform.             | [Details](services/coder)     |
| **CyberChef**    | Web app for encoding, decoding, encrypting, compressing, and analyzing data.            | [Details](services/cyberchef) |
| **Dockhand**     | Docker manager for local and remote hosts, free for home use.                           | [Details](services/dockhand)  |
| **Dozzle**       | Real-time log viewer for Docker containers.                                             | [Details](services/dozzle)    |
| **Forgejo**      | Community-governed fork of Gitea.                                                       | [Details](services/forgejo)   |
| **FossFLOW**     | Tool for drawing isometric infrastructure diagrams.                                     | [Details](services/fossflow)  |
| **Gitea**        | Git service with repositories, pull requests, issues, packages, and CI.                 | [Details](services/gitea)     |
| **GitSave**      | Backup tool for your Git repositories, run on a schedule.                               | [Details](services/gitsave)   |
| **Mailpit**      | Email testing tool that captures outgoing mail over SMTP for viewing and debugging.     | [Details](services/mailpit)   |
| **Node-RED**     | Low-code, flow-based tool for event-driven applications.                                | [Details](services/node-red)  |
| **Ollama**       | Runtime for large language models, with an OpenAI-compatible API and no login.          | [Details](services/ollama)    |
| **Portainer**    | Web interface to manage Docker containers, images, volumes, and networks.               | [Details](services/portainer) |
| **RunWisp**      | Cron daemon and process supervisor that keeps the output and exit code of every run.    | [Details](services/runwisp)   |
| **SearXNG**      | Metasearch engine that combines results from many search services without tracking.     | [Details](services/searxng)   |
| **Semaphore UI** | Web interface to run Ansible playbooks, Terraform, and scripts, with schedules.         | [Details](services/semaphore-ui) |

</details>

### Monitoring and analytics

<details>
<summary><b>13 services</b>, such as Beszel, Grafana, and Uptime Kuma</summary>

| Service                | Description                                                                           | Link                                  |
| ---------------------- | ------------------------------------------------------------------------------------- | ------------------------------------- |
| **Beszel Agent**       | Agent that sends system and Docker stats to a Beszel hub.                             | [Details](services/beszel-agent)      |
| **Beszel Hub**         | Server monitor with history, Docker stats, and alerts.                                | [Details](services/beszel-hub)        |
| **BitGauge**           | Speed test in the browser that measures the link from a device to your own server.    | [Details](services/bitgauge)          |
| **changedetection.io** | Monitor that watches web pages and notifies you when their content changes.           | [Details](services/changedetection-io) |
| **Gatus**              | Status page and scheduled health checks for websites and services.                   | [Details](services/gatus)             |
| **Grafana**            | Dashboards and alerts for metrics, logs, and traces from many data sources.           | [Details](services/grafana)           |
| **Homelable**          | Canvas that maps your homelab, with network scans and live status checks of devices.  | [Details](services/homelable)         |
| **Logchef**            | Log analytics interface for logs that already live in ClickHouse or VictoriaLogs.     | [Details](services/logchef)           |
| **portracker**         | Port tracker that discovers the services on your systems and maps the ports they use. | [Details](services/portracker)        |
| **SiteWatcher**        | Monitor for website uptime, response times, and expiring certificates and domains.    | [Details](services/sitewatcher)       |
| **Speedtest Tracker**  | Tool that runs scheduled internet speed tests and charts the results over time.       | [Details](services/speedtest-tracker) |
| **Umami**              | Web analytics that uses no cookies and collects no personal data.                     | [Details](services/umami)             |
| **Uptime Kuma**        | Monitor for websites and services that alerts you when they go down.                  | [Details](services/uptime-kuma)       |

</details>

### Smart home

<details>
<summary><b>2 services</b>: Frigate and Home Assistant</summary>

| Service            | Description                                                                                                     | Link                               |
| ------------------ | --------------------------------------------------------------------------------------------------------------- | ---------------------------------- |
| **Frigate**        | Network video recorder with real-time AI object detection for IP cameras, using an optional GPU or accelerator. | [Details](services/frigate)        |
| **Home Assistant** | Home automation platform for local control of smart devices.                                                    | [Details](services/home-assistant) |

</details>

### Utilities

<details>
<summary><b>10 services</b>, such as Gotify, Homebox, and ntfy</summary>

| Service            | Description                                                                                          | Link                               |
| ------------------ | ---------------------------------------------------------------------------------------------------- | ---------------------------------- |
| **ConvertX**       | Web file converter for more than a thousand formats.                                                 | [Details](services/convertx)       |
| **Gotify**         | Push notification server that shows messages from your scripts in its web interface and Android app. | [Details](services/gotify)         |
| **Homebox**        | Home inventory for items, with location, quantity, warranty, and purchase details.                   | [Details](services/homebox)        |
| **Kasm Workspaces** | Platform that streams desktops and apps to your browser, each in a container.                        | [Details](services/kasm-workspaces) |
| **LibreTranslate** | Machine translation service with a web interface and an API, running on your own server.             | [Details](services/libretranslate) |
| **LubeLogger**     | Tracker for vehicle maintenance and fuel use.                                                        | [Details](services/lubelogger)     |
| **Mini QR**        | Web app to create, style, and scan QR codes.                                                         | [Details](services/mini-qr)        |
| **ntfy**           | Notification service that lets scripts and apps push messages to phones and browsers over HTTP.      | [Details](services/ntfy)           |
| **Tracktor**       | Tracker for vehicle fuel use, maintenance, insurance, and documents, with renewal dates.             | [Details](services/tracktor)       |
| **Transmute**      | Converter and compressor for images, video, audio, and documents, with a web UI and API.             | [Details](services/transmute)      |

</details>

### Food and wellness

<details>
<summary><b>6 services</b>, such as KitchenOwl, Mealie, and Tandoor Recipes</summary>

| Service             | Description                                                                         | Link                           |
| ------------------- | ----------------------------------------------------------------------------------- | ------------------------------ |
| **Clean Slate**     | Calorie tracker for food, recipes, and exercise.                                    | [Details](services/clean-slate) |
| **KitchenOwl**      | Grocery list and recipe manager for households, with meal planning and expenses.    | [Details](services/kitchenowl) |
| **Mealie**          | Recipe manager and meal planner with shopping lists and imports from web addresses. | [Details](services/mealie)     |
| **openGym**         | Gym and body-weight tracker for routines and workouts.                              | [Details](services/opengym)    |
| **SparkyFitness**   | Tracker for food, exercise, sleep, and body measurements, for the whole family.     | [Details](services/sparkyfitness) |
| **Tandoor Recipes** | Recipe manager and meal planner with shopping lists.                                | [Details](services/tandoor-recipes) |

</details>

### Archived and unmaintained

Upstream has archived these projects, or has made no commit or published no new release image of them for 12 months, not counting nightly or development builds. The images that these stacks run get no security fixes, so they become more vulnerable over time as new flaws are found. Run them only on your tailnet, do not enable Tailscale Funnel for them, and move to a maintained alternative when you can.

<details>
<summary><b>7 services</b></summary>

| Service                | Description                                                                        | Status                            | Link                                   |
| ---------------------- | ---------------------------------------------------------------------------------- | --------------------------------- | -------------------------------------- |
| **Dockge**             | Web interface to manage Docker Compose stacks.                                     | No new release since March 2025   | [Details](services/dockge)             |
| **File Browser**       | Web file manager for one folder on your server.                                    | Archived                          | [Details](services/file-browser)       |
| **Haptic**             | Markdown note editor that keeps notes in the browser, not on the server.           | No commits since October 2025     | [Details](services/haptic)             |
| **Hemmelig**           | Encrypted secret sharing by link, with secrets deleted after reading or on expiry. | Archived                          | [Details](services/hemmelig)           |
| **IT-Tools**           | Online tools for developers and IT staff, such as converters and generators.       | No new release since October 2024 | [Details](services/it-tools)           |
| **MusicBrainz Picard** | MusicBrainz tag editor that writes tags and cover art, used in your browser.       | No new image since March 2025     | [Details](services/musicbrainz-picard) |
| **Pingvin Share**      | File sharing platform with links that can expire.                                  | Archived                          | [Details](services/pingvin-share)      |

</details>

## Manage your stacks

Run these commands from the folder of the service. [Manage your stacks](documentation/manage-stacks.md) has the full instructions.

### Update a stack

```sh
docker compose pull
docker compose up -d
```

This gets the newest images. ScaleTail does not audit the images that the stacks run, so update regularly and follow the security advisories of your apps. To update the stack files as well, see [Get newer stack files](documentation/manage-stacks.md#get-newer-stack-files).

### Change a stack

Put your changes in a [`compose.override.yaml`](documentation/manage-stacks.md#keep-your-changes-in-an-override-file) next to `compose.yaml`, or run the stack from [a copy outside the clone](documentation/manage-stacks.md#run-the-stack-from-a-copy). With a copy, `git pull` also leaves your `.env` alone.

### Remove a stack

```sh
docker compose down --volumes
```

This also deletes the Docker volumes of the stack. To remove everything, [delete the device and the folder](documentation/manage-stacks.md#remove-a-stack) too.

### Make an app public

Tailscale Funnel opens an app to the public internet. It is off by default. Secure the login of the app first, then follow [Turn Funnel on](documentation/serve-and-funnel.md#turn-funnel-on).

## Featured by Tailscale

In this video from the Tailscale [YouTube](https://grokipedia.com/page/YouTube) channel, [Alex](https://github.com/ironicbadger) deploys a ScaleTail service in under 10 minutes.

<p align="center">
  <a href="https://www.youtube.com/watch?v=ZoEZ7oHA7Gg"><img src="https://img.youtube.com/vi/ZoEZ7oHA7Gg/maxresdefault.jpg" alt="Watch &quot;We got self-hosted apps for days with ScaleTail&quot;" width="640"></a>
</p>

## Documentation

In this repository:

- [The standard ScaleTail setup](documentation/standard-setup.md): containers, addresses, data folders, and the settings in `.env`
- [Manage your stacks](documentation/manage-stacks.md): update, change, and remove a stack
- [Tailscale Serve and Funnel](documentation/serve-and-funnel.md): how requests reach an app, and how to make one public
- [Renamed stacks](documentation/renamed-stacks.md): what to do when a stack moved to a new folder
- [Free up port 53 on the Docker host](documentation/free-up-port-53.md): for DNS servers such as Pi-hole
- [Install Tailscale on an OpenPLi set-top box](documentation/tailscale-on-arm.md): without Docker

From Tailscale:

- [Tailscale documentation](https://tailscale.com/docs)
- [Tailscale with Docker](https://tailscale.com/docs/features/containers/docker) and its [configuration parameters](https://tailscale.com/docs/features/containers/docker/docker-params)
- [A deep dive into using Tailscale with Docker](https://tailscale.com/blog/docker-tailscale-guide)

## Get help

- **Something does not start?** Read "Troubleshooting" in the app's README, if it has that section, and check `docker compose logs`.
- **Have a question?** Ask in the [Tailscale Discord](https://discord.gg/tailscale).
- **Found a problem with a stack?** Open a [GitHub issue](https://github.com/tailscale-dev/ScaleTail/issues/new/choose).

## Contributing

New services, updates, and fixes are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains how, and the [service template](templates/service-template/) gives you a starting point.

Thank you to everyone who has contributed to ScaleTail:

<p align="center">
  <a href="https://github.com/tailscale-dev/ScaleTail/graphs/contributors"><img src="https://contrib.rocks/image?repo=tailscale-dev/ScaleTail" alt="ScaleTail contributors"></a>
</p>

<p align="center"><sub>Made with <a href="https://contrib.rocks">contrib.rocks</a>.</sub></p>

## Star history

<a href="https://star-history.com/#tailscale-dev/scaletail&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=tailscale-dev/scaletail&type=Date&theme=dark">
    <img src="https://api.star-history.com/svg?repos=tailscale-dev/scaletail&type=Date" alt="Star history chart">
  </picture>
</a>

## License

[MIT](LICENSE)
