#!/bin/bash

set -e

install_node() {
        curl -o- https://fnm.vercel.app/install | bash
        source $HOME/.zshrc
        fnm install --lts
}

fonts_installer() {
  local url_fonts="https://gitlab.com/irbinr1/fuentesnerdfonts.git"
  mkdir -p "$path_fonts"
  git clone --depth 1 "$url_fonts" "$path_fonts"
  local directoryOTF="/usr/local/share/fonts/OTF/"
  local directoryTTF="/usr/local/share/fonts/TTF/"

  if [[ ! -d "$directoryOTF" ]]; then
    mkdir -p "$directoryOTF"    
  fi

  if [[ ! -d "$directoryTTF" ]]; then
    mkdir -p "$directoryTTF"    
  fi

  sudo cp -vr "$path_fonts/NerdFonts/OTF/"* "$directoryOTF"
  sudo cp -vr "$path_fonts/NerdFonts/TTF/"* "$directoryTTF"

  sudo cp -vr "$path_fonts/Windows/fuentes_windows/fuentes_windowsOTF" "$directoryOTF"
  sudo cp -vr "$path_fonts/Windows/fuentes_windows/fuentes_windowsTTF" "$directoryTTF"

  sudo fc-cache -f -v

  rm -rf "$path_fonts/."

}
