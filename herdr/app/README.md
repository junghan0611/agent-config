# Herdr App — shared key bindings

`keys.json` is the current shared key snapshot. Herdr reads strict JSON; keep disabled bindings and notes here, not in the JSON. Setup copies the settings rather than symlinking them, and enables the shared Ctrl+B bindings only with `--prefix`.

## How we use it

Use **Herdr App as a dashboard across machines**. Keep the coordinator in a native Herdr tab and let Herdr notify you when its turn ends. Use a separate tab with tmux for siblings doing the work. No Herdr turn notifications from those tmux siblings is intentional: they report to the coordinator by Entwurf garden ID, can DM when needed, and remain available for direct conversation by attaching to their sessions. tmux still owns its sessions, windows, panes and `Alt+C` prefix, so the workflow also works over SSH without Herdr App.

For Herdr itself, `Ctrl+1`–`Ctrl+9` select spaces and `Alt+1`–`Alt+9` select tabs. `Ctrl+Tab` / `Ctrl+Shift+Tab` cycle spaces; `Alt+Tab` / `Alt+Shift+Tab` cycle tabs when the window manager lets them through. `Ctrl+PageUp/PageDown` also moves between spaces and `Alt+PageUp/PageDown` between tabs. `Alt+Left/Right`, `Alt+Up/Down`, and `Ctrl+Shift+PageUp/PageDown` move through the Agents list in its current order. They do not filter by status. `Alt+Shift+Up` and `Alt+Home` both focus the first agent in the current navigation order without resetting the sidebar scroll. The direct pane controls (`Alt+h/j/k/l`, `Alt+Shift+h/j/k/l`, `Ctrl+Shift+O/E/X/Z`) act on Herdr panes, not tmux panes.

## Install and copy

On NixOS, install with [`scripts/herdr-app-nixos.sh`](https://github.com/junghan0611/nixos-config/blob/main/scripts/herdr-app-nixos.sh) and use the **`herdr-app-nixos`** launcher, including for `status`. The plain upstream binary may not resolve desktop libraries on NixOS.

From the repository root, choose either the prefix-free baseline or the optional example:

```sh
./run.sh setup:herdr-app             # shared keys, no Herdr prefix
./run.sh setup:herdr-app --prefix    # shared keys + Ctrl+B prefix
herdr-app-nixos status
```

The command copies `keys.json`, backing up the previous regular file if it differs. `--prefix` also copies only the mod's `main.js` and `mod.json`; it refuses to replace an existing modified mod. Both use `~/.config/herdr-app` (or an absolute `HERDR_APP_HOME`). No symlinks, binary installation, layout change, restart, or tmux edits. To disable the Herdr prefix again, rerun without `--prefix`; an already installed mod remains idle without its bindings.

Keep `Ctrl+Shift+V` bound to Herdr's `terminal.paste`: passing the key straight through broke clipboard paste in this setup. `Shift+Insert` is also bound to `terminal.paste`.

## Parked bindings (not active)

| Section | Key | Action | Note |
|---|---|---|---|
| `global` | `ctrl-shift-v` | `pane.split:right` | Use `Ctrl+Shift+O` for a right split; keep `Ctrl+Shift+V` for paste. |
| `global` | `ctrl-shift-s` | `pane.split:down` | Parked for Emacs. |
| `global` | `ctrl-shift-l` | `layout.switch` | Switches layouts. |
| `terminal` | `alt-u` | `{"command":"terminal.scroll","args":{"pages":-0.5}}` | Half-page up. |
| `terminal` | `alt-v` | `{"command":"terminal.scroll","args":{"pages":0.5}}` | Half-page down. |

The [tmux-prefix example](../layout/tmux-prefix/RECIPE.md) stays separate from the baseline. Herdr takes `Ctrl+B` when enabled, `Alt+C` still reaches tmux, and `Ctrl+B Ctrl+B` sends a literal prefix to the focused terminal. `Ctrl+B ?` shows bindings; `Esc` dismisses the popup.
