#!/usr/bin/env bash
# pickerplus.tmux — TPM entry point.
# Reads @pickerplus-* user options and registers keybindings.

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS_DIR="$CURRENT_DIR/scripts"

opt() {
  # opt <option-name> <fallback>
  local v
  v="$(tmux show-option -gqv "$1")"
  [[ -z "$v" ]] && v="$2"
  echo "$v"
}

# ── Read options ────────────────────────────────────────────────
session_bind=$(opt   "@pickerplus-session-bind"   "C-f")
session_prefix=$(opt "@pickerplus-session-prefix" "off")
window_bind=$(opt    "@pickerplus-window-bind"    "w")
pane_bind=$(opt      "@pickerplus-pane-bind"      "p")

# ── Snapshot consumer-facing settings into private options.
# The runtime scripts read the underscored copies so user changes don't
# silently take effect until plugin reload (consistent across all popups).
# ────────────────────────────────────────────────────────────────
tmux set-option -g @pickerplus-_paths        "$(opt "@pickerplus-paths"        "")"
tmux set-option -g @pickerplus-_ls-command   "$(opt "@pickerplus-ls-command"   "eza --tree --level=2 --all --color=always --icons")"
tmux set-option -g @pickerplus-_popup-width  "$(opt "@pickerplus-popup-width"  "75%")"
tmux set-option -g @pickerplus-_popup-height "$(opt "@pickerplus-popup-height" "75%")"
tmux set-option -g @pickerplus-_session-icon "$(opt "@pickerplus-session-icon" "󰒲 ")"
tmux set-option -g @pickerplus-_window-icon  "$(opt "@pickerplus-window-icon"  "󰕮 ")"
tmux set-option -g @pickerplus-_pane-icon    "$(opt "@pickerplus-pane-icon"    "󰋱 ")"

# ── Bind keys ───────────────────────────────────────────────────
if [[ "$session_prefix" == "on" ]]; then
  tmux bind-key "$session_bind" run-shell "$SCRIPTS_DIR/session.sh"
else
  tmux bind-key -n "$session_bind" run-shell "$SCRIPTS_DIR/session.sh"
fi

# Window and pane pickers are always prefix-bound (they're rarer ops)
tmux bind-key "$window_bind" run-shell "$SCRIPTS_DIR/window.sh"
tmux bind-key "$pane_bind"   run-shell "$SCRIPTS_DIR/pane.sh"
