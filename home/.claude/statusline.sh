#!/usr/bin/env bash
set -euo pipefail

source "$HOME/.local/share/dotfiles/lib/progress-bar.sh"

input="$(cat)"

model="$(jq -r '.model.display_name // empty' <<< "$input")"
five_hour="$(jq -r '.rate_limits.five_hour.used_percentage // empty | floor' <<< "$input")"
seven_day="$(jq -r '.rate_limits.seven_day.used_percentage // empty | floor' <<< "$input")"

status=""

if [[ -n "$model" ]]; then
    status+="$model"
fi

if [[ -n "$five_hour" ]]; then
    status+=" │ 5h $(render_progress_bar "$five_hour") ${five_hour}%"
fi

if [[ -n "$seven_day" ]]; then
    status+=" │ 7d $(render_progress_bar "$seven_day") ${seven_day}%"
fi

echo "$status"
