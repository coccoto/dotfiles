#!/usr/bin/env bash
set -euo pipefail

[[ -z "${TMUX:-}" || -z "${TMUX_PANE:-}" ]] && exit 0

hook_event_name="$(jq -r '.hook_event_name // ""')"

if [[ "$hook_event_name" == "SessionEnd" ]]; then
    tmux set-option -uw -t "$TMUX_PANE" @claude_status
    tmux set-option -uw -t "$TMUX_PANE" @claude_pane
    exit 0
fi

case "$hook_event_name" in
    SessionStart)     icon="⚪" ;;
    UserPromptSubmit) icon="🔵" ;;
    Notification)     icon="🟡" ;;
    Stop)             icon="🟢" ;;
    *)                exit 0     ;;
esac

tmux set-option -w -t "$TMUX_PANE" @claude_status "$icon "
tmux set-option -w -t "$TMUX_PANE" @claude_pane "$TMUX_PANE"
