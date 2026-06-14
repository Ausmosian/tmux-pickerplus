#!/usr/bin/env bash
# Picker over existing tmux sessions + subdirectories of @pickerplus-paths.
# Modes: pick (default), list (for fzf reload), kill, rename.
set -euo pipefail

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/session.sh"
PREVIEW_SCRIPT="$(dirname "$SCRIPT")/preview.sh"

opt() {
  local v
  v="$(tmux show-option -gqv "$1")"
  [[ -z "$v" ]] && v="$2"
  echo "$v"
}

PATHS=$(opt        "@pickerplus-_paths"        "")
POPUP_W=$(opt      "@pickerplus-_popup-width"  "75%")
POPUP_H=$(opt      "@pickerplus-_popup-height" "75%")
ICON=$(opt         "@pickerplus-_session-icon" "󰒲 ")

list_input() {
  tmux list-sessions -F '#{session_name}' 2>/dev/null || true
  if [[ -n "$PATHS" ]]; then
    # shellcheck disable=SC2086
    find $PATHS -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort
  fi
}

case "${1:-pick}" in
  list)
    list_input
    ;;
  kill)
    [[ -d "$2" ]] && exit 0
    tmux kill-session -t "$2" 2>/dev/null || true
    ;;
  rename)
    [[ -d "$2" ]] && exit 0
    printf '\nRename session "%s" → ' "$2" >&2
    read -r new_name </dev/tty
    [[ -z "$new_name" ]] && exit 0
    tmux rename-session -t "$2" "$new_name" 2>/dev/null || true
    ;;
  pick|*)
    selected=$(
      list_input \
        | fzf-tmux -p "$POPUP_W,$POPUP_H" \
            --ansi --reverse --border \
            --border-label=" ${ICON} Switch session " \
            --header=$'Enter: switch/create  C-x: kill  C-r: rename\n' \
            --header-first \
            --prompt=" ❯ " \
            --pointer='▶' \
            --preview="$PREVIEW_SCRIPT {}" \
            --preview-window=right,55%,, \
            --bind '?:toggle-preview' \
            --bind "ctrl-x:execute-silent($SCRIPT kill {})+reload($SCRIPT list)" \
            --bind "ctrl-r:execute($SCRIPT rename {})+reload($SCRIPT list)" \
            --scrollbar '▌▐'
    ) || exit 0
    [[ -z "$selected" ]] && exit 0
    if [[ -d "$selected" ]]; then
      name=$(basename "$selected" | tr '. ' '__')
      if tmux has-session -t="$name" 2>/dev/null; then
        tmux switch-client -t "$name"
      else
        tmux new-session -ds "$name" -c "$selected"
        tmux switch-client -t "$name"
      fi
    else
      tmux switch-client -t "$selected"
    fi
    ;;
esac
