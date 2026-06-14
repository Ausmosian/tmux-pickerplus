#!/usr/bin/env bash
# Generic preview helper used by session.sh.
# Args: $1 = entry (a session name or a directory path)
arg="$1"

opt() {
  local v
  v="$(tmux show-option -gqv "$1")"
  [[ -z "$v" ]] && v="$2"
  echo "$v"
}

if [[ -d "$arg" ]]; then
  ls_cmd=$(opt "@pickerplus-_ls-command" "eza --tree --level=2 --all --color=always --icons")
  # shellcheck disable=SC2086
  $ls_cmd "$arg" 2>/dev/null
elif tmux has-session -t="$arg" 2>/dev/null; then
  tmux capture-pane -ep -t "$arg" 2>/dev/null
else
  echo "(no preview available)"
fi
