# ScaleTail

[![GitHub stars](https://img.shields.io/github/stars/tailscale-dev/ScaleTail)](https://github.com/tailscale-dev/ScaleTail/stargazers)
[![License](https://img.shields.io/github/license/tailscale-dev/ScaleTail)](LICENSE)
[![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=fff)](https://www.docker.com/)
[![Tailscale](https://img.shields.io/badge/Tailscale-cccccc?logo=tailscale&logoColor=fff)](https://tailscale.com/)

ScaleTail is a collection of ready-to-run [Docker Compose](https://docs.docker.com/compose) stacks that connect self-hosted applications to your [tailnet](https://tailscale.com/docs/concepts/tailnet). Each stack runs a Tailscale sidecar container, so the application joins your tailnet as its own device. Most stacks publish the application at an HTTPS address such as `https://vaultwarden.<tailnet>.ts.net`, reachable from your tailnet only.

## Table of contents

- [Featured by Tailscale](#featured-by-tailscale)
- [Quickstart](#quickstart)
- [Available configurations](#available-configurations)
  - [Networking and security](#networking-and-security)
  - [Media and entertainment](#media-and-entertainment)
  - [Productivity and collaboration](#productivity-and-collaboration)
  - [Dashboards and visualization](#dashboards-and-visualization)
  - [Development tools](#development-tools)
  - [Monitoring and analytics](#monitoring-and-analytics)
  - [Smart home](#smart-home)
  - [Utilities](#utilities)
  - [Food and wellness](#food-and-wellness)
  - [Archived and unmaintained](#archived-and-unmaintained)
- [Update a stack](#update-a-stack)
- [Keep your changes out of the clone](#keep-your-changes-out-of-the-clone)
- [Remove a stack](#remove-a-stack)
- [Get help](#get-help)
- [Tailscale Serve and Funnel](#tailscale-serve-and-funnel)
- [Documentation](#documentation)
- [Contributors](#contributors)
- [Contributing](#contributing)
- [Star history](#star-history)
- [License](#license)

## Featured by Tailscale

In this video from the Tailscale [YouTube](https://grokipedia.com/page/YouTube) channel, [Alex](https://github.com/ironicbadger) deploys a ScaleTail service in under 10 minutes.

[![Watch "We got self-hosted apps for days with ScaleTail"](https://img.youtube.com/vi/ZoEZ7oHA7Gg/maxresdefault.jpg)](https://www.youtube.com/watch?v=ZoEZ7oHA7Gg)

## Quickstart

You need:

- A [Linux](https://grokipedia.com/page/Linux) host with [Docker Engine](https://docs.docker.com/engine/install/), Docker Compose 2.23.1 or later, and [Git](https://git-scm.com/). Check the Compose version with `docker compose version`.
- [MagicDNS](https://tailscale.com/docs/features/magicdns) and [HTTPS certificates](https://tailscale.com/docs/how-to/set-up-https-certificates) enabled for your tailnet, on the [DNS](https://console.tailscale.com/admin/dns) page of the admin console. Without them, the `https://` address of a stack does not work. With HTTPS enabled, device names appear in public [certificate transparency](https://grokipedia.com/page/Certificate_Transparency) logs.

1. **Create an auth key** on the [Keys](https://console.tailscale.com/admin/settings/keys) page of the admin console.

   - Leave **Ephemeral** off. Tailscale removes an ephemeral device 30 to 60 minutes after it goes offline, for example when you stop the stack.
   - Turn on **Pre-approved** if your tailnet uses [device approval](https://tailscale.com/docs/features/access-control/device-management/device-approval).
   - Turn on **Reusable** to use the key for more than one stack.

2. **Get the stacks and choose a service.**

   ```sh
   git clone https://github.com/tailscale-dev/ScaleTail.git
   cd ScaleTail/services/<service>
   ```

   Replace `<service>` with the directory from the **Details** link in [Available configurations](#available-configurations), for example `uptime-kuma`.

3. **Read the service README.** "Before you start" lists what the service needs beyond these steps, such as secrets to generate. Until you set them, Compose stops with an error such as `required variable DB_PASSWORD is missing a value`.

4. **Edit `.env`.** Open the hidden file `.env`, for example with `nano .env`. Paste your auth key after `TS_AUTHKEY=` and set the values that the service README asks for.

5. **Start the stack.**

   ```sh
   docker compose up -d
   docker compose ps
   ```

   The application starts after the `tailscale` container reports `healthy`. If a container is not running, read the logs with `docker compose logs`.

6. **Open the service.** From a device in your tailnet, open the address from "At a glance" in the service README, usually `https://<SERVICE>.<tailnet>.ts.net`.

   - `<SERVICE>` is the value of `SERVICE` in `.env`.
   - `<tailnet>.ts.net` is your [tailnet DNS name](https://tailscale.com/docs/concepts/tailnet-name), for example `tail1234.ts.net`.
   - The first request can take up to a minute, because Tailscale requests the certificate at that moment.

   Then follow "First run" in the service README. Some stacks have no web interface, and their service README says how to reach them.

7. **Keep the device connected.** Its node key expires after 180 days by default. To prevent that, disable key expiry for the device on the [Machines](https://console.tailscale.com/admin/machines) page.

Every stack starts from the same [standard setup](documentation/standard-setup.md), which explains the containers, the tailnet address, the data folders, and the settings in `.env`.

If you use [Arcane](services/arcane/README.md#scaletail-templates), you can also create most stacks from its web interface, without a clone of this repository.

## Available configurations

### Networking and security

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

### Media and entertainment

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

### Productivity and collaboration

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

### Dashboards and visualization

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

### Development tools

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

### Monitoring and analytics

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

### Smart home

| Service            | Description                                                                                                     | Link                               |
| ------------------ | --------------------------------------------------------------------------------------------------------------- | ---------------------------------- |
| **Frigate**        | Network video recorder with real-time AI object detection for IP cameras, using an optional GPU or accelerator. | [Details](services/frigate)        |
| **Home Assistant** | Home automation platform for local control of smart devices.                                                    | [Details](services/home-assistant) |

### Utilities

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

### Food and wellness

| Service             | Description                                                                         | Link                           |
| ------------------- | ----------------------------------------------------------------------------------- | ------------------------------ |
| **Clean Slate**     | Calorie tracker for food, recipes, and exercise.                                    | [Details](services/clean-slate) |
| **KitchenOwl**      | Grocery list and recipe manager for households, with meal planning and expenses.    | [Details](services/kitchenowl) |
| **Mealie**          | Recipe manager and meal planner with shopping lists and imports from web addresses. | [Details](services/mealie)     |
| **openGym**         | Gym and body-weight tracker for routines and workouts.                              | [Details](services/opengym)    |
| **SparkyFitness**   | Tracker for food, exercise, sleep, and body measurements, for the whole family.     | [Details](services/sparkyfitness) |
| **Tandoor Recipes** | Recipe manager and meal planner with shopping lists.                                | [Details](services/tandoor-recipes) |

### Archived and unmaintained

Upstream has archived these projects, or has made no commit or published no new release image of them for 12 months, not counting nightly or development builds. The images that these stacks run get no security fixes, so they become more vulnerable over time as new flaws are found. Run them only on your tailnet, do not enable Tailscale Funnel for them, and move to a maintained alternative when you can.

| Service                | Description                                                                        | Status                            | Link                                   |
| ---------------------- | ---------------------------------------------------------------------------------- | --------------------------------- | -------------------------------------- |
| **Dockge**             | Web interface to manage Docker Compose stacks.                                     | No new release since March 2025   | [Details](services/dockge)             |
| **File Browser**       | Web file manager for one folder on your server.                                    | Archived                          | [Details](services/file-browser)       |
| **Haptic**             | Markdown note editor that keeps notes in the browser, not on the server.           | No commits since October 2025     | [Details](services/haptic)             |
| **Hemmelig**           | Encrypted secret sharing by link, with secrets deleted after reading or on expiry. | Archived                          | [Details](services/hemmelig)           |
| **IT-Tools**           | Online tools for developers and IT staff, such as converters and generators.       | No new release since October 2024 | [Details](services/it-tools)           |
| **MusicBrainz Picard** | MusicBrainz tag editor that writes tags and cover art, used in your browser.       | No new image since March 2025     | [Details](services/musicbrainz-picard) |
| **Pingvin Share**      | File sharing platform with links that can expire.                                  | Archived                          | [Details](services/pingvin-share)      |

## Update a stack

Any software can become vulnerable over time, as new flaws are found in it and in what it depends on. ScaleTail does not audit the images that the stacks run. Update your stacks regularly, follow the security advisories of the applications you run, and keep them on your tailnet. The stacks under [Archived and unmaintained](#archived-and-unmaintained) get no fixes from upstream.

The Tailscale container uses the `stable` image tag, and most applications use `latest`. To get newer images, run this from the service directory:

```sh
docker compose pull
docker compose up -d
```

To get the latest version of the stacks, update your clone. Git does not overwrite files that you changed, such as `.env`, so set your changes aside first:

```sh
git stash
git pull
git stash pop
```

If `git stash pop` reports a conflict in `.env`, open the file, keep your values, delete the `<<<<<<<`, `=======`, and `>>>>>>>` lines, then run `git reset` and `git stash drop`.

Before you restart the stack, read the "Upgrading" section of the service README, if it has one. When a stack moved to a new folder, follow [Renamed stacks](documentation/renamed-stacks.md) instead.

## Keep your changes out of the clone

This section is optional. The steps in [Quickstart](#quickstart) work as they are. Use one of these options when you run several stacks, or when `git pull` or switching branches runs into your `.env` or into data that the containers wrote as root.

### Run the stack from a copy

Copy the service directory out of the clone, before the first start, and run the stack from the copy:

```sh
cp -R ScaleTail/services/<service> ~/stacks/<service>
cd ~/stacks/<service>
```

Your `.env`, the Tailscale state, and the application data now live outside the clone, so `git pull` in the clone never conflicts with them. A copy no longer follows the repository, so to pick up changes, update the clone and compare the files:

```sh
git -C ScaleTail pull
diff ScaleTail/services/<service>/compose.yaml ~/stacks/<service>/compose.yaml
diff ScaleTail/services/<service>/.env ~/stacks/<service>/.env
```

The `.env` comparison also lists the values you set yourself. Look for variables that are new upstream, such as a new required secret, and add them to your copy.

Read the "Upgrading" section of the service README before you apply a change.

### Keep your changes in an override file

To stay in the clone, put your changes to `compose.yaml` in a file named `compose.override.yaml` (singular) next to it. Compose reads both files without extra options, and `git pull` never touches an untracked file. Entries in `volumes` and `environment` replace the entry with the same container path or variable name, so an override can also move data out of the clone:

```yaml
services:
  tailscale:
    volumes:
      - /srv/scaletail/<service>/ts/state:/var/lib/tailscale
  application:
    volumes:
      - /srv/scaletail/<service>/data:/config
```

Use the container path from the `volumes` of the application in `compose.yaml`. Check the result with `docker compose config`. The override file does not cover `.env`, which is tracked, so keep using `git stash` for it, or run the stack from a copy.

## Remove a stack

From the service directory, run `docker compose down --volumes`. To remove the stack completely, also remove the device on the [Machines](https://console.tailscale.com/admin/machines) page and delete the service directory. It contains the Tailscale state in `./ts/state` and the application data. The containers create some of these folders as root, so deleting them may need `sudo`.

## Get help

- Read the "Troubleshooting" section of the service README, and check the logs with `docker compose logs`.
- Ask questions in the [Tailscale Discord](https://discord.gg/tailscale).
- Report a problem with a stack in a [GitHub issue](https://github.com/tailscale-dev/ScaleTail/issues/new/choose).

## Tailscale Serve and Funnel

Every stack has two containers that share one network: a Tailscale container and the application. [Tailscale Serve](https://tailscale.com/docs/features/tailscale-serve) and [Tailscale Funnel](https://tailscale.com/docs/features/tailscale-funnel) are two ways to let other people reach the application through the Tailscale container.

![Diagram with two paths into a ScaleTail stack. Path 1, Serve: a device in your tailnet opens https://<service>.<tailnet>.ts.net, and Serve in the Tailscale container forwards the request to the application at 127.0.0.1:80. Path 2, Funnel: a visitor on the internet reaches the same Serve through a Funnel relay server run by Tailscale, but only when AllowFunnel is true.](images/tailscale-serve-funnel.svg)

### Serve: your tailnet only

1. A device in your tailnet opens `https://<service>.<tailnet>.ts.net`. The traffic travels through Tailscale, encrypted by [WireGuard](https://grokipedia.com/page/WireGuard).
2. The Tailscale container receives it on port 443 and ends the HTTPS connection with a certificate for that name.
3. Serve forwards the request to the application. Both containers share one network namespace, so the application is at `127.0.0.1` and its internal port, for example `127.0.0.1:80`.

Serve is on in every stack that sets `TS_SERVE_CONFIG`. Only devices in your tailnet can use it, and your tailnet policy can restrict them further.

### Funnel: the public internet

Funnel is off by default. Stacks that use Serve keep it off with `"AllowFunnel":{"$${TS_CERT_DOMAIN}:443":false}` in `compose.yaml`. Umami has an opt-in public mode; see its README.

When you turn Funnel on, a second path opens next to the first:

1. A visitor without Tailscale opens the same address. The name resolves to a Funnel relay server run by Tailscale, not to your machine.
2. The relay opens a TCP proxy to your Tailscale container. It passes the traffic on and cannot read it, because the HTTPS connection still ends in your container.
3. From there, the request follows the same Serve route to the application.

The Serve route does not change. Funnel only adds a way in for visitors from outside your tailnet.

### Turn Funnel on

1. Add `funnel` to `nodeAttrs` in your tailnet policy file for the device, as described in [Tailscale Funnel](https://tailscale.com/docs/features/tailscale-funnel).
2. In `compose.yaml`, change `false` to `true` in the `AllowFunnel` line.
3. Recreate the stack with `docker compose up -d --force-recreate`.

Funnel is in beta and listens only on ports 443, 8443, and 10000. It requires MagicDNS and HTTPS certificates, as in the Quickstart. Anyone on the internet can then reach the application, so turn on its login first.

## Documentation

In this repository:

- [The standard ScaleTail setup](documentation/standard-setup.md)
- [Renamed stacks](documentation/renamed-stacks.md)
- [Free up port 53 on the Docker host](documentation/free-up-port-53.md)
- [Install Tailscale on an OpenPLi set-top box (without Docker)](documentation/tailscale-on-arm.md)

From Tailscale:

- [Tailscale documentation](https://tailscale.com/docs)
- [Docker](https://tailscale.com/docs/features/containers/docker) and its [configuration parameters](https://tailscale.com/docs/features/containers/docker/docker-params)
- [Tailscale Serve](https://tailscale.com/docs/features/tailscale-serve)
- [Tailscale Funnel](https://tailscale.com/docs/features/tailscale-funnel)
- [A deep dive into using Tailscale with Docker](https://tailscale.com/blog/docker-tailscale-guide)

## Contributors

Thank you to everyone who has contributed to ScaleTail.

<a href="https://github.com/tailscale-dev/ScaleTail/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=tailscale-dev/ScaleTail" alt="ScaleTail contributors" />
</a>

Made with [contrib.rocks](https://contrib.rocks).

## Contributing

To add or update a service, follow [CONTRIBUTING.md](CONTRIBUTING.md) and start from the [service template](templates/service-template/).

## Star history

[![Star History Chart](https://api.star-history.com/svg?repos=tailscale-dev/scaletail&type=Date)](https://star-history.com/#tailscale-dev/scaletail&Date)

## License

[MIT](LICENSE)
