#!/usr/bin/env bash
set -euo pipefail

source "$HOME/.local/share/dotfiles/lib/manifest.sh"

projects_file="$(dirname "$0")/projects"

[[ -f "$projects_file" ]] || cp "$projects_file.example" "$projects_file"

entries="$(read_manifest "$projects_file" 3)"

[[ -z "$entries" ]] && exit 0

menu_items=()

while read -r project_name shortcut project_dir <&3; do
    menu_items+=("$project_name" "$shortcut" "send-keys Space C-u 'cd $project_dir' Enter")
done 3<<< "$entries"

tmux display-menu -T Projects "${menu_items[@]}"
