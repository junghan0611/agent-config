# Herdr App — shared key bindings

`keys.json` is the prefix-free baseline. Herdr reads strict JSON; keep disabled bindings and notes here, not in the JSON. This is a copy-in/copy-out workflow, not a symlink or automatic sync.

## How we use it

Use **Herdr App to move between machines**. Usually open one Herdr tab per machine and attach to tmux inside it. Let **tmux own the actual session, windows, panes and prefix keys**: the same workflow remains usable over SSH or in another terminal without Herdr App. Leave the Herdr prefix off. The direct Herdr pane controls are still available for the occasional split outside tmux: `Alt+h/j/k/l` to focus, `Alt+Shift+h/j/k/l` to swap, `Ctrl+Shift+O/E` to split right/down, `Ctrl+Shift+X` to close and `Ctrl+Shift+Z` to zoom. These act on Herdr panes, not tmux panes.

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
