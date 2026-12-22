#!/usr/bin/env sh
set -eu

: "${HOME:?HOME is not set}"

REPO=$(CDPATH= cd -- "$(dirname -- "$(readlink -f -- "$0")")" && pwd)

# Default XDG locations.
DATA_HOME=$HOME/.local/share
CONFIG_HOME=$HOME/.config
CACHE_HOME=$HOME/.cache
BIN_DIR=$HOME/.local/bin

APP_DIR=$DATA_HOME/matshell
LINK=$BIN_DIR/matshell
FORCE_CONFIG=0
UNINSTALL=0

usage() {
    printf 'Usage: %s [--force-config] [--uninstall]\n' "$0"
}

for arg in "$@"; do
    case "$arg" in
        --force-config)
            FORCE_CONFIG=1
            ;;
        --uninstall)
            UNINSTALL=1
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            printf 'Unknown option: %s\n' "$arg" >&2
            usage >&2
            exit 1
            ;;
    esac
done

if [ "$UNINSTALL" -eq 1 ]; then
    printf 'Uninstalling matshell...\n'
    rm -rf "$APP_DIR"
    rm -f "$LINK"
    printf 'Uninstallation complete. Config and cache were left in place.\n'
    exit 0
fi

dep() {
    command -v "$1" >/dev/null 2>&1 || {
        printf '\033[31mmissing dependency: %s\033[0m\n' "$1" >&2
        exit 1
    }
}

warn() {
    command -v "$1" >/dev/null 2>&1 || {
        printf '\033[33mwarning: %s not installed, may break functionality in some parts\033[0m\n' "$1" >&2
    }
}

dep qs
dep python3
dep niri
warn matugen
warn wpctl
warn brightnessctl
warn busctl
warn systemctl
warn alacritty
warn playerctl

install_file() {
    src=$1
    dest=$2

    if [ -e "$dest" ]; then
        if [ "$FORCE_CONFIG" -ne 1 ]; then
            printf 'Keeping existing %s\n' "$dest"
            return 0
        fi

        backup=$dest.bak.$(date +%s)
        cp -a "$dest" "$backup"
        printf 'Backed up %s -> %s\n' "$dest" "$backup"
    fi

    mkdir -p "$(dirname "$dest")"
    cp -a "$src" "$dest"
}

install_niri_config() {
    niri_dir=$CONFIG_HOME/niri
    niri_config=$niri_dir/config.kdl

    if [ -e "$niri_config" ]; then
        printf 'Keeping existing %s\n' "$niri_config"
        printf '\nAdd these to your niri config if not already present:\n'
        printf '    spawn-sh-at-startup "matshell"\n'
        printf '    include optional=true "~/.cache/matshell/niri.kdl"\n'
        printf '\nOptional menu binds:\n'
        printf '    Mod+D { spawn-sh "matshell ipc call matshell toggleApplicationMenu"; }\n'
        printf '    Mod+Shift+D { spawn-sh "matshell ipc call matshell toggleWallpaperMenu"; }\n'
        return 0
    fi

    mkdir -p "$niri_dir"
    cp "$REPO/.config/niri/niri.kdl" "$niri_config"
    printf 'Installed %s\n' "$niri_config"

    if [ ! -e "$niri_dir/binds.kdl" ]; then
        cp "$REPO/.config/niri/binds.kdl" "$niri_dir/binds.kdl"
        printf 'Installed %s\n' "$niri_dir/binds.kdl"
    fi
}

minstall() {
    printf 'Installing matshell...\n'
    rm -rf "$APP_DIR"
    mkdir -p "$APP_DIR" "$BIN_DIR"
    cp -a "$REPO/src/matshell/." "$APP_DIR/"
    chmod +x "$APP_DIR/matshell"
    ln -sfn "$APP_DIR/matshell" "$LINK"

    mkdir -p "$CACHE_HOME/matshell"

    install_file "$REPO/.config/matugen/config.toml" \
        "$CONFIG_HOME/matugen/config.toml"
    install_file "$REPO/.config/matugen/templates/matshell.txt" \
        "$CONFIG_HOME/matugen/templates/matshell.txt"
    install_file "$REPO/.config/matugen/templates/niri.kdl" \
        "$CONFIG_HOME/matugen/templates/niri.kdl"

    install_niri_config

    case ":$PATH:" in
        *":$BIN_DIR:"*) ;;
        *)
            printf '\033[33mwarning: %s is not in PATH; add it so matshell can be launched\033[0m\n' "$BIN_DIR" >&2
            ;;
    esac
}

printf 'Go ahead with installation? [y/n]: '
read -r reply || reply=n
case "$reply" in
    [yY]|[yY][eE][sS])
        printf 'Proceeding with installation...\n'
        minstall
        ;;
    *)
        printf 'Installation cancelled.\n'
        exit 0
        ;;
esac
