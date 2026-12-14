os_package_manager() {
    echo "dnf"
}

os_install_packages() {
    sudo dnf copr enable -y jdxcode/mise

    sudo dnf install -y "$@"
}

os_configure() {
    local dotfiles="$1"

    setx.exe WEZTERM_CONFIG_FILE "$(wslpath -w "$HOME/.config/wezterm/wezterm.lua")" > /dev/null
}
