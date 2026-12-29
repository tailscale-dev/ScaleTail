# Memos

[Memos](https://usememos.com/) is a note-taking app for short Markdown notes, shown on a timeline.

This stack runs Memos with a Tailscale sidecar, as described in [the standard setup](../../documentation/standard-setup.md).

## At a glance

| Item          | Value                            |
| ------------- | -------------------------------- |
| Web interface | `https://memos.<tailnet>.ts.net` |
| Service port  | `5230`                           |
| Image         | `neosmemo/memos:stable`          |
| Data          | `./memos-data`                   |

## Before you start

Set this value in `.env`. Compose stops with an error if it is empty.

- **`TAILNET_NAME`.** Your Tailnet name, the part between the service name and `.ts.net`, for example `tail1234`. `compose.yaml` builds the address `https://<SERVICE>.<TAILNET_NAME>.ts.net` from it, as `MEMOS_INSTANCE_URL`.

## Deviations from the standard setup

- **Public address.** `compose.yaml` builds `MEMOS_INSTANCE_URL` from `SERVICE` and `TAILNET_NAME`, so keep both in line with the name of the Tailnet device. Memos uses this address for its links and for the login with another provider.
- **Database.** `MEMOS_DRIVER=sqlite` makes Memos store its data in a SQLite database in the data folder.

## First run

Open the web interface and sign up. The first account becomes the administrator.

## Upgrading

### Address in `.env`

Earlier versions of this stack had a sample address for `MEMOS_INSTANCE_URL` in `compose.yaml`, which you had to replace. The new `compose.yaml` builds `MEMOS_INSTANCE_URL` from `SERVICE` and the new variable `TAILNET_NAME` in `.env`. Compose stops with an error until you set `TAILNET_NAME`. Use the Tailnet name from your current `MEMOS_INSTANCE_URL`.

If your current address is not `https://<SERVICE>.<TAILNET_NAME>.ts.net`, such as a custom domain, keep it in a [`compose.override.yaml`](../../documentation/manage-stacks.md#keep-your-changes-in-an-override-file):

```yaml
services:
  application:
    environment:
      MEMOS_INSTANCE_URL: https://memos.example.com
```

## Links

- [Memos documentation](https://usememos.com/docs)
- [Memos source code](https://github.com/usememos/memos)
