#!/usr/bin/env bash
# Picker over panes everywhere except the current pane, with actions to
# join (as split into current window) / switch to / kill / set title.
# Modes: pick (default), list, kill, rename, switch.
set -euo pipefail

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/pane.sh"
CURRENT_PANE=$(tmux display -p '#{session_name}:#{window_index}.#{pane_index}')
CURRENT_WIN=$(tmux display -p '#{session_name}:#{window_index}')

opt() {
  local v
  v="$(tmux show-option -gqv "$1")"
  [[ -z "$v" ]] && v="$2"
  echo "$v"
}

POPUP_W=$(opt "@pickerplus-_popup-width"  "75%")
POPUP_H=$(opt "@pickerplus-_popup-height" "75%")
ICON=$(opt    "@pickerplus-_pane-icon"    "󰋱 ")

list_input() {
  tmux list-panes -a -F '#{session_name}:#{window_index}.#{pane_index} [#{pane_current_command}] #{pane_current_path}' \
    | grep -vF "${CURRENT_PANE} "
}

target_field() { echo "$1" | awk '{print $1}'; }

case "${1:-pick}" in
  list)   list_input ;;
  kill)   tmux kill-pane -t "$(target_field "$2")" 2>/dev/null || true ;;
  rename)
    t=$(target_field "$2")
    printf '\nSet title for pane "%s" → ' "$t" >&2
    read -r n </dev/tty
    [[ -z "$n" ]] && exit 0
    tmux select-pane -t "$t" -T "$n" 2>/dev/null || true
    ;;
  switch)
    t=$(target_field "$2")
    s="${t%%:*}"
    tmux switch-client -t "$s" \; select-pane -t "$t"
    ;;
  pick|*)
    selected=$(
      list_input \
        | fzf-tmux -p "$POPUP_W,$POPUP_H" \
            --ansi --reverse --border \
            --border-label=" ${ICON} Pull pane → ${CURRENT_WIN} " \
            --header=$'Enter: join  C-s: switch  C-x: kill  C-r: title\n' \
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
    tmux join-pane -h -s "$target"
    ;;
esac
