# Manage your stacks

This page describes how to update a stack, change it without conflicts in Git, and remove it. Run the `docker compose` commands from the service directory, for example `ScaleTail/services/uptime-kuma`.

## Update a stack

Any software can become vulnerable over time, as new flaws are found in it and in what it depends on. ScaleTail does not audit the images that the stacks run. Update your stacks regularly, follow the security advisories of the applications you run, and keep them on your tailnet. Stacks that ScaleTail [removed](removed-stacks.md) get no fixes from upstream.

### Get newer images

The Tailscale container uses the `stable` image tag, and most applications use `latest`. To get newer images, run:

```sh
docker compose pull
docker compose up -d
```

### Get newer stack files

1. Set your changes aside and update your clone. Git does not overwrite files that you changed, such as `.env`:

   ```sh
   git stash
   git pull
   git stash pop
   ```

   If `git stash pop` reports a conflict in `.env`, open the file, keep your values, and delete the `<<<<<<<`, `=======`, and `>>>>>>>` lines. Then run `git reset` and `git stash drop`.

2. Read the "Upgrading" section of the service README, if it has one. When the stack moved to a new folder, follow [Renamed stacks](renamed-stacks.md) instead of the next step. When the stack is no longer in ScaleTail, follow [Removed stacks](removed-stacks.md).

3. Apply the changes. The option also rewrites the Tailscale Serve configuration, which a plain `docker compose up -d` leaves as it was:

   ```sh
   docker compose up -d --force-recreate
   ```

## Keep your changes out of the clone

This is optional. Use one of these two options when you run several stacks, or when `git pull` or switching branches runs into your `.env` or into data that the containers wrote as root.

### Run the stack from a copy

Copy the service directory out of the clone before the first start, and run the stack from the copy:

```sh
cp -R ScaleTail/services/<service> ~/stacks/<service>
cd ~/stacks/<service>
```

Your `.env`, the Tailscale state, and the application data now live outside the clone, so `git pull` never conflicts with them.

A copy no longer follows the repository. To pick up changes, update the clone and compare the files:

```sh
git -C ScaleTail pull
diff ScaleTail/services/<service>/compose.yaml ~/stacks/<service>/compose.yaml
diff ScaleTail/services/<service>/.env ~/stacks/<service>/.env
```

The `.env` comparison also lists the values you set yourself. Look for variables that are new upstream, such as a new required secret, and add them to your copy. Read the "Upgrading" section of the service README before you apply a change.

### Keep your changes in an override file

To stay in the clone, put your changes to `compose.yaml` in a file named `compose.override.yaml` (singular) next to it. Compose reads both files without extra options, and `git pull` never touches an untracked file.

Entries in `volumes` and `environment` replace the entry with the same container path or variable name, so an override can also move data out of the clone:

```yaml
services:
  tailscale:
    volumes:
      - /srv/scaletail/<service>/ts/state:/var/lib/tailscale
  application:
    volumes:
      - /srv/scaletail/<service>/data:/config
```

Use the container path from the `volumes` of the application in `compose.yaml`. Check the result with `docker compose config`.

The override file does not cover `.env`, which Git tracks. Keep using `git stash` for it, or run the stack from a copy.

## Remove a stack

1. Stop the stack and delete its containers and Docker volumes:

   ```sh
   docker compose down --volumes
   ```

2. Remove the device on the [Machines](https://console.tailscale.com/admin/machines) page of the admin console.

3. Delete the service directory. It contains the Tailscale state in `./ts/state` and the application data, so copy anything you want to keep first. The containers create some of these folders as root, so deleting them may need `sudo`.
