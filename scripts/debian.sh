#!/bin/bash

set -e

check_package() {
    if ! dpkg -s "$1" >/dev/null 2>&1; then
        install_package "$1"
    fi
}

apps=(
    "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz"
    "https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-gnu.zip"
)

# ╔══════════════════════════════════════════════════════════╗
# ║                     Iniciando Script                     ║
# ╚══════════════════════════════════════════════════════════╝

source $HOME/.config/user-dirs.dirs
path_repo="$XDG_DOWNLOAD_DIR/GitRepos"
SCRIPTS_CORE="$(dirname "$0")/core.sh"
source "$SCRIPTS_CORE"

check_package "curl"
zsh_installer
install_node 
sudo apt-get install -y alacritty tmux fasfetch lsd bat

# rm -rf "$LOG_LINU"
