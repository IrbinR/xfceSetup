#!/bin/bash

set -e
set -o pipefail

check_package() {
    if ! dpkg -s "$1" >/dev/null 2>&1; then
        install_package "$1"
    fi
}

# ╔══════════════════════════════════════════════════════════╗
# ║                     Iniciando Script                     ║
# ╚══════════════════════════════════════════════════════════╝

source $HOME/.config/user-dirs.dirs

LOG_ZSH="$HOME/.local/share/zshLog"
LOG_DEBIAN="$HOME/.local/share/debianLog"
mkdir -p "$LOG_DEBIAN"
LOGFILE_DEBIAN="$LOG_DEBIAN/debian.log"

SCRIPTS_CORE="$(dirname "$0")/core.sh"
source "$SCRIPTS_CORE"

if [[ -f "$LOGFILE_DEBIAN" ]]; then
    LAST_STEP=$(tail -n 1 $LOGFILE_DEBIAN)
else
    LAST_STEP=0
fi

check_package "curl"

if [[ "$LAST_STEP" -lt 1 ]]; then
    app_store
    printf "1\n" >"$LOGFILE_DEBIAN"
fi

if [[ "$LAST_STEP" -lt 2 ]]; then
    zsh_installer
    printf "2\n" >"$LOGFILE_DEBIAN"
    rm -rf "$LOG_ZSH"
fi

if [[ "$LAST_STEP" -lt 3 ]]; then
    install_node
    printf "3\n" >>"$LOGFILE_DEBIAN"
fi

if [[ "$LAST_STEP" -lt 4 ]]; then
    fonts_installer
    printf "4\n" >>"$LOGFILE_DEBIAN"
fi

if [[ "$LAST_STEP" -lt 5 ]]; then
    install_package "alacritty" "tmux" "fastfetch" "lsd" "bat"
    printf "5\n" >>"$LOGFILE_DEBIAN"
fi

# rm -rf "$LOG_LINUX"
rm -rf "$directory_download_apps"
