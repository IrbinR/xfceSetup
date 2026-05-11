#!/bin/bash

set -e

check_package() {
    if ! dpkg -s "$1" >/dev/null 2>&1; then
	    sudo apt-get install "$1" -y
    fi
}

install_node() {
	curl -o- https://fnm.vercel.app/install | bash
	source $HOME/.zshrc
	fnm install --lts
}

apps=(
	"https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz"
	"https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-gnu.zip"
)


source $HOME/.config/user-dirs.dirs
path_fonts="$XDG_DOWNLOAD_DIR/GitRepos"
SCRIPTS_DIR="$(dirname "$0")/core.sh"
source "$SCRIPTS_DIR"

sudo apt-get install alacritty tmux fasfetch lsd bat -y
