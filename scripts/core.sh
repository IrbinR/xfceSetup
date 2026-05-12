#!/bin/bash

set -e

install_package() {
    case "$LINUX" in
        "debian")
            sudo apt-get install -y "$@"
            ;;
        "archlinux")
            sudo pacman -S --noconfirm "$@"
            ;;
        *)
            sudo dnf install -y "$@"
            ;;
    esac
}

# Instalador de node
install_node() {
    curl -o- https://fnm.vercel.app/install | bash
    source $HOME/.zshrc
    fnm install --lts
}

# Instalador de fuentes
fonts_installer() {
    local url_fonts="https://gitlab.com/irbinr1/fuentesnerdfonts.git"
    mkdir -p "$path_repo"
    git clone --depth 1 "$url_fonts" "$path_repo"
    local directoryOTF="/usr/local/share/fonts/OTF/"
    local directoryTTF="/usr/local/share/fonts/TTF/"

    if [[ ! -d "$directoryOTF" ]]; then
        mkdir -p "$directoryOTF"
    fi

    if [[ ! -d "$directoryTTF" ]]; then
        mkdir -p "$directoryTTF"
    fi

    sudo cp -vr "$path_repo/NerdFonts/OTF/"* "$directoryOTF"
    sudo cp -vr "$path_repo/NerdFonts/TTF/"* "$directoryTTF"

    sudo cp -vr "$path_repo/Windows/fuentes_windows/fuentes_windowsOTF" "$directoryOTF"
    sudo cp -vr "$path_repo/Windows/fuentes_windows/fuentes_windowsTTF" "$directoryTTF"

    sudo fc-cache -f -v

    rm -rf "$path_repo/."
}

# Instalación shell ZSH
zsh_installer() {
    local LOG_ZSH="$HOME/.local/share/zshLog"
    if [[ ! -d "$LOG_ZSH" ]]; then
        mkdir -p "$LOG_ZSH"
    fi

    LOGFILE="$LOG_ZSH/zsh_install.log"

    #Leer el último estado guardado
    if [[ -f $LOGFILE ]]; then
        LAST_STEP=$(tail -n 1 $LOGFILE)
    else
        LAST_STEP=0
    fi

    if [[ "$LAST_STEP" -lt 1 ]]; then
        install_package "zsh"
        printf "1\n" >"$LOGFILE"
    fi

    if [[ "$LAST_STEP" -lt 2 ]]; then
        sudo usermod --shell /usr/bin/zsh root
        sudo usermod --shell /usr/bin/zsh $USER
        if [[ ! -f "$HOME/.zshrc" ]]; then
            printf "# Zsh configuration file created automatically" > "$HOME/.zshrc"
        fi
        printf "2\n" >>"$LOGFILE"

        cat <<EOF
╔══════════════════════════════════════════════════════════╗
║           Instrucción después de cerrar sesión           ║
╚══════════════════════════════════════════════════════════╝
┌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┐
╎  Se cerrara sesión, vuelva a ingresar, después ejecute   ╎
╎    nuevamente este mismo script para continuar con la    ╎
╎                       instalación.                       ╎
└╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌╌┘
EOF
        read -p "Presione ENTER para cerrar sesión "
        kill -9 -1
    fi

    if [[ "$LAST_STEP" -lt 3 ]]; then
        cat <<EOF
╔══════════════════════════════════════════════════════════╗
║              CONTINUANDO CON LA INSTALACION              ║
╚══════════════════════════════════════════════════════════╝
EOF

        curl -fsSL https://raw.githubusercontent.com/zimfw/install/master/install.zsh | zsh

        printf "3\n" >>"$LOGFILE"
    fi

    if [[ "$LAST_STEP" -lt 4 ]]; then
        local path_zim="$HOME/.zimrc"
        sed -i "s|zmodule asciiship|#zmodule asciiship|" "$path_zim"

        source $HOME/.config/user-dirs.dirs
        install_package starship 
        cat <<EOF >>"$HOME/.zshrc"
  # ====================================================
  # |                      STARSHIP                    |
  # ====================================================
  eval "\$(starship init zsh)"
EOF
        rm -rf "$LOG_ZSH"
    fi

}
