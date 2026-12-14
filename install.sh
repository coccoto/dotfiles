#!/usr/bin/env bash
set -euo pipefail

dotfiles="$(cd "$(dirname "$0")" && pwd)"

source "$dotfiles/lib/os.sh"
source "$dotfiles/lib/manifest.sh"

load_os() {
    local dotfiles="$1"
    local os="$2"

    if [[ -z "$os" ]]; then
        echo "対応していない OS です" >&2
        exit 1
    fi

    source "$dotfiles/install/$os.sh"
}

check_package_manager() {
    local package_manager
    package_manager="$(os_package_manager)"

    if ! command -v "$package_manager" > /dev/null 2>&1; then
        echo "$package_manager が見つかりません" >&2
        exit 1
    fi
}

confirm_continue() {
    local message="$1"

    echo "$message"

    local answer
    read -r -p "続けますか？ [y/N] " answer
    if [[ "$answer" != [yY] ]]; then
        echo "セットアップを中止しました" >&2
        exit 1
    fi
}

install_packages() {
    local packages_file="$1"
    local os="$2"

    local entries
    entries="$(read_os_manifest "$packages_file" "$os" 2)"

    [[ -z "$entries" ]] && return

    local packages=()

    local package
    while read -r package <&3; do
        packages+=("$package")
    done 3<<< "$entries"

    confirm_continue "次のパッケージをインストールします: ${packages[*]}"

    os_install_packages "${packages[@]}"
}

replace_symlink() {
    local source_path="$1"
    local link_path="$2"

    if [[ -e "$link_path" && ! -L "$link_path" ]]; then
        echo "${link_path/$HOME/\$HOME} はシンボリックリンクではありません。移動または削除してから再実行してください" >&2
        exit 1
    fi

    ln -sfn "$source_path" "$link_path"
}

create_links() {
    local links_file="$1"
    local os="$2"
    local dotfiles="$3"

    local entries
    entries="$(read_os_manifest "$links_file" "$os" 3)"

    [[ -z "$entries" ]] && return

    local source_pattern target_dir source_path
    while read -r source_pattern target_dir <&3; do
        target_dir="${target_dir/#\~/$HOME}"
        mkdir -p "$target_dir"

        for source_path in "$dotfiles"/$source_pattern; do
            [[ ! -e "$source_path" ]] && continue

            replace_symlink "$source_path" "$target_dir/$(basename "$source_path")"
        done
    done 3<<< "$entries"
}

fetch_git() {
    local url="$1"
    local tool_dir="$2"

    if [[ -d "$tool_dir/.git" ]]; then
        git -C "$tool_dir" fetch --quiet
        git -C "$tool_dir" reset --quiet --hard '@{u}'
    else
        git clone --quiet "$url" "$tool_dir"
    fi
}

fetch_zip() {
    local url="$1"
    local tool_dir="$2"

    local tmp_dir
    tmp_dir="$(mktemp -d)"

    curl -fsSL -o "$tmp_dir/download.zip" "$url"
    rm -rf "$tool_dir"
    unzip -q "$tmp_dir/download.zip" -d "$tool_dir"

    rm -rf "$tmp_dir"
}

install_tools() {
    local tools_file="$1"
    local os="$2"
    local data_dir="$3"
    local bin_dir="$4"

    local entries
    entries="$(read_os_manifest "$tools_file" "$os" 4)"

    [[ -z "$entries" ]] && return

    local command_names=()

    local url command_path command_name
    while read -r url command_path command_name <&3; do
        command_names+=("$command_name")
    done 3<<< "$entries"

    confirm_continue "次のツールをインストールします: ${command_names[*]}"

    local tool_dir
    while read -r url command_path command_name <&3; do
        tool_dir="$data_dir/$command_name"

        case "$url" in
            *.git)
                fetch_git "$url" "$tool_dir"
                ;;
            *.zip)
                fetch_zip "$url" "$tool_dir"
                ;;
            *)
                echo "対応していない形式です: $url" >&2
                exit 1
                ;;
        esac

        replace_symlink "$tool_dir/$command_path" "$bin_dir/$command_name"
    done 3<<< "$entries"
}

run_installers() {
    local installers_file="$1"
    local os="$2"

    local entries
    entries="$(read_os_manifest "$installers_file" "$os" 3)"

    [[ -z "$entries" ]] && return

    local command_names=()

    local url command_name
    while read -r url command_name <&3; do
        command_names+=("$command_name")
    done 3<<< "$entries"

    confirm_continue "次のインストーラーを実行します: ${command_names[*]}"

    while read -r url command_name <&3; do
        curl -fsSL "$url" | bash
    done 3<<< "$entries"
}

install_mise_tools() {
    local entries
    entries="$(mise ls --global --json | jq -r 'keys[]')"

    [[ -z "$entries" ]] && return

    local tool_names=()

    local tool_name
    while read -r tool_name <&3; do
        tool_names+=("$tool_name")
    done 3<<< "$entries"

    confirm_continue "次の mise ツールをインストールします: ${tool_names[*]}"

    mise install --quiet "${tool_names[@]}"
    mise upgrade --quiet "${tool_names[@]}"
}

check_path() {
    local bin_dir="$1"

    if [[ ":$PATH:" != *":$bin_dir:"* ]]; then
        echo "PATH に ${bin_dir/$HOME/\$HOME} がありません。mise を有効にしてください" >&2
    fi
}

main() {
    local dotfiles="$1"

    echo "セットアップを開始します"

    local data_dir="$HOME/.local/share/dotfiles"
    local bin_dir="$HOME/.local/bin"

    local os
    os="$(detect_os)"

    load_os "$dotfiles" "$os"
    check_package_manager
    install_packages "$dotfiles/install/packages" "$os"

    mkdir -p "$data_dir/tools" "$bin_dir"

    create_links "$dotfiles/install/links" "$os" "$dotfiles"
    os_configure "$dotfiles"
    install_tools "$dotfiles/install/tools" "$os" "$data_dir/tools" "$bin_dir"
    run_installers "$dotfiles/install/installers" "$os"
    install_mise_tools

    check_path "$bin_dir"

    echo "セットアップが完了しました"
}

main "$dotfiles"
