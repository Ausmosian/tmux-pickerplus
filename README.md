# tmux-pickerplus

Three minimal fzf-tmux pickers, one consistent UI:

| Picker | Default key | What it does |
|---|---|---|
| **Session picker** | `Ctrl-f` (no prefix) | Fuzzy over existing sessions + project subdirs. Enter switches/creates. `Ctrl-x` kills, `Ctrl-r` renames. |
| **Window picker** | `prefix + w` | Fuzzy over windows in *other* sessions. Enter moves into current. `Ctrl-s` jumps, `Ctrl-x` kills, `Ctrl-r` renames. |
| **Pane picker** | `prefix + p` | Fuzzy over panes anywhere except current. Enter joins as horizontal split. `Ctrl-s` jumps, `Ctrl-x` kills, `Ctrl-r` sets pane title. |

All three share the same fzf-tmux popup style: border, prompt, pointer, preview pane on the right, `?` toggles preview.

## Install (TPM)

```tmux
set -g @plugin 'Ausmosian/tmux-pickerplus'

# REQUIRED — space-separated parent directories whose subdirs become sessionizer targets
set -g @pickerplus-paths "$HOME/code $HOME/work"
```

Then `prefix + I` in tmux to install.

## Configuration

| Option | Default | What it does |
|---|---|---|
| `@pickerplus-paths` | (none — must set) | Space-separated parent dirs scanned for project subdirectories |
| `@pickerplus-session-bind` | `C-f` | Key for the session picker |
| `@pickerplus-session-prefix` | `off` | If `on`, session picker needs prefix too |
| `@pickerplus-window-bind` | `w` | Key for the window picker (always prefix) |
| `@pickerplus-pane-bind` | `p` | Key for the pane picker (always prefix) |
| `@pickerplus-ls-command` | `eza --tree --level=2 --all --color=always --icons` | Command run on highlighted directory for preview |
| `@pickerplus-popup-width` | `75%` | fzf-tmux popup width |
| `@pickerplus-popup-height` | `75%` | fzf-tmux popup height |
| `@pickerplus-session-icon` | `󰒲 ` | Nerd Font glyph in the session picker border label |
| `@pickerplus-window-icon` | `󰕮 ` | Nerd Font glyph in the window picker border label |
| `@pickerplus-pane-icon` | `󰋱 ` | Nerd Font glyph in the pane picker border label |

Examples:

```tmux
# Make session picker use prefix + f instead of Ctrl-f
set -g @pickerplus-session-prefix 'on'
set -g @pickerplus-session-bind 'f'

# Use bat preview for files when in a project dir
set -g @pickerplus-ls-command 'ls -la'

# Bigger popup
set -g @pickerplus-popup-width '90%'
set -g @pickerplus-popup-height '85%'

# Plain text labels (no Nerd Font required)
set -g @pickerplus-session-icon ''
set -g @pickerplus-window-icon ''
set -g @pickerplus-pane-icon ''
```

## Theming

This plugin **does not ship colors**. It inherits from:
- Your terminal's color theme (Ghostty, kitty, etc.) for ANSI palette
- Your `FZF_DEFAULT_OPTS` if set, for fzf-specific styling

So whatever you've configured globally for fzf will show through here too. Consistent across all your pickers.

## Inside the popup — keys

| Key | Action |
|---|---|
| `Enter` | Primary action (switch / move / join) |
| `Ctrl-s` | Switch to it (window/pane pickers only) |
| `Ctrl-x` | Kill the highlighted entity |
| `Ctrl-r` | Rename (for panes: set pane title) |
| `?` | Toggle preview pane on/off |
| `Esc` | Close the popup |

## Dependencies

- **tmux ≥ 3.2** — for `display-popup` and `bind-key -T root`
- **fzf** + **fzf-tmux** — the picker UI
- **eza** — optional, only used by the default `@pickerplus-ls-command`. If unavailable, override with `ls -la` or `tree`.

## License

MIT
