# Removed stacks

ScaleTail removes a stack when its upstream project is archived, or has published no new image of the tag that the stack uses for 12 months. Nightly and development builds do not count. The image of such a stack gets no security fixes, so it becomes more vulnerable over time as new flaws are found.

| Stack              | Removed       | Reason                                                     | Last version           | Similar stacks in ScaleTail                                                                                                      |
| ------------------ | ------------- | ---------------------------------------------------------- | ---------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| Dockge             | December 2026 | No new image since March 2025                              | [affed11][dockge]      | [Arcane](../services/arcane/README.md), [Dockhand](../services/dockhand/README.md), [Portainer](../services/portainer/README.md) |
| DumbDo             | December 2026 | No new image since December 2025                           | [affed11][dumbdo]      | [Donetick](../services/donetick/README.md), [Vikunja](../services/vikunja/README.md)                                             |
| File Browser       | December 2026 | Archived in August 2026, with known security issues        | [affed11][filebrowser] | [copyparty](../services/copyparty/README.md), [NextExplorer](../services/nextexplorer/README.md)                                 |
| Haptic             | December 2026 | No new image since September 2024                          | [affed11][haptic]      | [flatnotes](../services/flatnotes/README.md), [Memos](../services/memos/README.md), [Nanote](../services/nanote/README.md)       |
| Hemmelig           | December 2026 | Archived in October 2026                                   | [affed11][hemmelig]    | None                                                                                                                             |
| IT-Tools           | December 2026 | No new image since October 2024                            | [affed11][it-tools]    | [CyberChef](../services/cyberchef/README.md)                                                                                     |
| MusicBrainz Picard | December 2026 | No new image since March 2025; Picard itself is maintained | [affed11][picard]      | None                                                                                                                             |
| Pingvin Share      | December 2026 | Archived, and no new image since May 2025                  | [affed11][pingvin]     | [Gokapi](../services/gokapi/README.md)                                                                                           |

The link under "Last version" opens the files of the stack in the last commit that has them.

## What the removal changes

Your containers keep running, and your data stays on your disk. You can keep the stack, but it gets no updates from ScaleTail or from upstream. Run it only on your tailnet, do not enable Tailscale Funnel for it, and move to a maintained alternative when you can.

## You run the stack from a copy

Nothing changes for a copy outside the clone, as described in [Run the stack from a copy](manage-stacks.md#run-the-stack-from-a-copy). To remove it, follow [Remove a stack](manage-stacks.md#remove-a-stack).

## You run the stack in the clone

When you update the clone, Git deletes `compose.yaml`, and `docker compose` no longer works in the folder. Git keeps the files that it does not track, such as `./ts/state` and the data folder, and an `.env` that you changed.

Replace `<stack>` with the folder of the stack, such as `it-tools`, and run the commands from the root of the clone.

1. If you already updated the clone, get `compose.yaml` back. Replace `<commit>` with the commit under "Last version":

   ```sh
   git restore --source=<commit> -- services/<stack>/compose.yaml
   ```

   When `git stash pop` reported a conflict in the `.env` of the stack, the file still has your values. Run `git reset` and `git stash drop`. When you never changed `.env`, it is gone too: get it back in the same way as `compose.yaml`.

2. To remove the stack, follow [Remove a stack](manage-stacks.md#remove-a-stack), and skip the next steps.

3. To keep the stack, stop it and move its folder out of the clone. The containers created some of the files as `root`, so use `sudo`:

   ```sh
   cd services/<stack>
   docker compose down
   cd ../..
   mkdir -p ~/stacks
   sudo mv services/<stack> ~/stacks/
   ```

4. Start the stack from its new folder. It keeps its device, its address, and its data:

   ```sh
   cd ~/stacks/<stack>
   docker compose up -d
   ```

[dockge]: https://github.com/tailscale-dev/ScaleTail/tree/affed114fd70da2c49859428aca930aa3fc49859/services/dockge
[dumbdo]: https://github.com/tailscale-dev/ScaleTail/tree/affed114fd70da2c49859428aca930aa3fc49859/services/dumbdo
[filebrowser]: https://github.com/tailscale-dev/ScaleTail/tree/affed114fd70da2c49859428aca930aa3fc49859/services/file-browser
[haptic]: https://github.com/tailscale-dev/ScaleTail/tree/affed114fd70da2c49859428aca930aa3fc49859/services/haptic
[hemmelig]: https://github.com/tailscale-dev/ScaleTail/tree/affed114fd70da2c49859428aca930aa3fc49859/services/hemmelig
[it-tools]: https://github.com/tailscale-dev/ScaleTail/tree/affed114fd70da2c49859428aca930aa3fc49859/services/it-tools
[picard]: https://github.com/tailscale-dev/ScaleTail/tree/affed114fd70da2c49859428aca930aa3fc49859/services/musicbrainz-picard
[pingvin]: https://github.com/tailscale-dev/ScaleTail/tree/affed114fd70da2c49859428aca930aa3fc49859/services/pingvin-share
