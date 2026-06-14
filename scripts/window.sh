#!/usr/bin/env bash
# Picker over windows in OTHER sessions, with actions to move/switch/kill/rename.
# Modes: pick (default), list, kill, rename, switch.
set -euo pipefail

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/window.sh"
CURRENT_SESSION=$(tmux display -p '#{session_name}')

opt() {
  local v
  v="$(tmux show-option -gqv "$1")"
  [[ -z "$v" ]] && v="$2"
  echo "$v"
}

POPUP_W=$(opt "@pickerplus-_popup-width"  "75%")
POPUP_H=$(opt "@pickerplus-_popup-height" "75%")
ICON=$(opt    "@pickerplus-_window-icon"  "󰕮 ")

list_input() {
  tmux list-windows -a -F '#{session_name}:#{window_index} #{window_name} [#{window_panes}p]' \
    | grep -v "^${CURRENT_SESSION}:"
}

target_field() { echo "$1" | awk '{print $1}'; }

case "${1:-pick}" in
  list)   list_input ;;
  kill)   tmux kill-window -t "$(target_field "$2")" 2>/dev/null || true ;;
  rename)
    t=$(target_field "$2")
    printf '\nRename window "%s" → ' "$t" >&2
    read -r n </dev/tty
    [[ -z "$n" ]] && exit 0
    tmux rename-window -t "$t" "$n" 2>/dev/null || true
    ;;
  switch)
    t=$(target_field "$2")
    s="${t%%:*}"
    tmux switch-client -t "$s" \; select-window -t "$t"
    ;;
  pick|*)
    selected=$(
      list_input \
        | fzf-tmux -p "$POPUP_W,$POPUP_H" \
            --ansi --reverse --border \
            --border-label=" ${ICON} Pull window → ${CURRENT_SESSION} " \
            --header=$'Enter: move  C-s: switch  C-x: kill  C-r: rename\n' \
            --header-first \
            --prompt=" ❯ " \
            --pointer='▶' \
            --preview='tmux capture-pane -ep -t $(echo {} | awk "{print \$1}")' \
            --preview-window=right,55%,, \
            --bind '?:toggle-preview' \
            --bind "ctrl-x:execute-silent($SCRIPT kill {})+reload($SCRIPT list)" \
            --bind "ctrl-r:execute($SCRIPT rename {})+reload($SCRIPT list)" \
            --bind "ctrl-s:execute-silent($SCRIPT switch {})+abort" \
            --scrollbar '▌▐'
    ) || exit 0
    [[ -z "$selected" ]] && exit 0
    target=$(target_field "$selected")
    tmux move-window -s "$target" -t :
    tmux select-window -t :$
    ;;
esac
