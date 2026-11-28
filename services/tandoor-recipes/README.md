# Tandoor Recipes

[Tandoor Recipes](https://tandoor.dev/) is a recipe manager with meal planning and shopping lists.

This stack runs Tandoor Recipes with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                                                             |
| ------------- | ----------------------------------------------------------------- |
| Web interface | `https://tandoor-recipes.<tailnet>.ts.net`                        |
| Service port  | `9001`                                                            |
| Images        | `vabene1111/recipes:latest`                                       |
|               | `postgres:16-alpine`                                              |
| Data          | `./tandoor-recipes-data/mediafiles` (uploaded images and files)   |
|               | `./tandoor-recipes-data/staticfiles` (files of the web interface) |
|               | `./tandoor-recipes-data/database` (PostgreSQL database)           |

## Before you start

Set these values in `.env`:

- **`SECRET_KEY`.** A long random value. Generate one with `openssl rand -hex 32`. Compose stops with an error if it is empty.
- **`POSTGRES_PASSWORD`.** A random password of letters and digits. Compose stops with an error if it is empty.
- **`ALLOWED_HOSTS`.** The name of the device on your Tailnet, `tandoor-recipes.<tailnet>.ts.net`. Tandoor answers requests for other host names with error `400`.

## Deviations from the standard setup

- **Extra container.** The stack runs a `database` container with PostgreSQL. It uses the network of the `tailscale` container as well, so Tandoor reaches it at `127.0.0.1`. PostgreSQL listens only on the loopback address of the device, so other devices on your Tailnet cannot reach it.
- **Service port.** `TANDOOR_PORT` makes Tandoor listen on the port from `SERVICEPORT`, which is `9001`.
- **The container reads the whole `.env` file.** The `application` container loads `.env` through `env_file`. Every variable in that file is therefore present in its environment, except `TS_AUTHKEY`. `compose.yaml` sets it to an empty value for it, because only the `tailscale` container uses the auth key.

## First run

The first start can take a few minutes, because Tandoor prepares its database. Then open the web interface. Tandoor sends you to the setup page, where you create the first account.

## Upgrading

### New folder name

This stack moved from `services/tandoor` to `services/tandoor-recipes`, and the default `SERVICE` changed from `tandoor` to `tandoor-recipes`. To keep your device, its address, and your data, keep `SERVICE=tandoor` in your `.env`. [Renamed stacks](../../documentation/renamed-stacks.md) describes how to move a stack that you run in the clone.

### Secrets in `.env`

Earlier versions of this stack had sample values for `SECRET_KEY` and `POSTGRES_PASSWORD` in `.env`. They are now empty, and Compose stops with an error until you set them. If you already run the stack, keep the values that you use now. This is required for the database password, because the database applies it only at the first start. If you kept the sample value, set `POSTGRES_PASSWORD=REPLACE_WITH_RANDOM_ALPHANUMERIC_PASSWORD` again. The database still uses it.

Earlier versions listened on all addresses of the device, so PostgreSQL was reachable from your Tailnet. This version makes it listen on localhost only. Your data stays in place. Run `docker compose up -d` to recreate the `database` container. Any tool that connects to the database from another device stops working.

## Links

- [Tandoor Recipes documentation](https://docs.tandoor.dev/)
- [Tandoor Recipes source code](https://github.com/TandoorRecipes/recipes)
