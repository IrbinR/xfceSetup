#!/bin/bash

set -e
set -o pipefail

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
    if [ -n "$XDG_DATA_HOME" ]; then
        local FNM_PATH="$XDG_DATA_HOME/fnm"
    else
        local FNM_PATH="$HOME/.local/share/fnm"
    fi

    curl -o- https://fnm.vercel.app/install | bash
    export PATH="$FNM_PATH:$PATH"
    if command -v fnm &>/dev/null; then
        eval "$(fnm env --shell zsh)"
        fnm install --lts
        fnm use --lts
        echo "✓ Node.js instalado en $FNM_PATH"
    else
        echo "✗ Error: fnm no se instaló correctamente."
        cat <<EOF
┏╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍┓
╏          Vuelve a ejecutar el script install.sh          ╏
┗╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍┛
EOF
        return 1
    fi
}

# Instalador de fuentes
fonts_installer() {

    local directoryOTF="/usr/local/share/fonts/OTF/"
    local directoryTTF="/usr/local/share/fonts/TTF/"

    sudo mkdir -p "$directoryOTF" "$directoryTTF"

    echo "Instalando NerdFonts..."
    sudo cp -vr "$path_repo/NerdFonts/OTF/"* "$directoryOTF"
    sudo cp -vr "$path_repo/NerdFonts/TTF/"* "$directoryTTF"

    echo "Instalando Fuentes de Windows..."
    sudo cp -vr "$path_repo/Windows/fuentes_windows/fuentes_windowsOTF/"* "$directoryOTF"
    sudo cp -vr "$path_repo/Windows/fuentes_windows/fuentes_windowsTTF/"* "$directoryTTF"

    sudo fc-cache -f -v
    echo "✓ Instalación completa y caché actualizado."

    rm -rf "$path_repo"
}

# Instalación shell ZSH
zsh_installer() {
    mkdir -p "$LOG_ZSH"

    LOGFILE="$LOG_ZSH/zsh_install.log"

    #Leer el último estado guardado
    local LAST_STEP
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
            printf "# Zsh configuration file created automatically" >"$HOME/.zshrc"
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
        printf "4\n" >>"$LOGFILE"
    fi

}

safe_download() {
    local url=$1
    local max_retries=3
    local count=0

    local name=$(basename "$url")

    if [[ "$url" == *.git ]]; then
        local repo_save=$(basename "$url" .git)
        if [[ -d "$path_repo/$repo_save" ]]; then
            echo "⏭️  El repositorio $repo_save ya existe, saltando..."
            return 0
        fi
    else
        if [[ -f "$directory_download_apps/$name" ]]; then
            echo "⏭️  El archivo $name ya existe, saltando..."
            return 0
        fi
    fi

    echo "───[ Procesando: $name ]───"

    until
        if [[ "$url" == *.git ]]; then
            local repo_name=$(basename "$url" .git)
            local final_dest="$path_repo/$repo_name"
            git clone --depth 1 "$url" "$final_dest"
        else
            mkdir -p "$directory_download_apps"
            wget -q --show-progress -P "$directory_download_apps" "$url" || curl -L "$url" -o "$directory_download_apps/$name"
        fi
    do
        count=$((count + 1))
        if [ $count -lt $max_retries ]; then
            echo "🔄 Error detectado. Reintentando ($count/$max_retries)..."
            if [[ "$url" == *.git ]]; then
                rm -rf "$path_repo/$(basename "$url" .git)"
            fi
            sleep 2
        else
            echo "🛑 Fallo crítico tras $max_retries intentos en: $url"
            return 1
        fi
    done

    echo "✅ Operación completada con éxito."
}

app_store() {
    local exit_code=0
    for url in "${apps[@]}"; do
        if ! safe_download "$url"; then
            exit_code=1
        fi
    done

    if [[ $exit_code -eq 1 ]]; then
        echo "⚠️ Error: Algunas descargas fallaron."
        echo "Por favor, verifica tu conexión y vuelve a ejecutar el script."
        return 1
    else
        return 0
    fi
}

unzip_package() {
    local file="$1"
    case "$file" in
        *.tar.gz | *.tgz) tar -xzf "$file" -C "$directory_download_apps" ;;
        *.tar.xz)         tar -xJf "$file" -C "$directory_download_apps" ;;
        *.zip)            unzip -q -o "$file" -d "$directory_download_apps" ;;
        *.tar)            tar -xf "$file" -C "$directory_download_apps" ;;
        *) echo "⚠️ No se reconoce el formato de: $file" ;;
    esac
}

extract_downloaded_apps() {
    echo "📦 Extrayendo paquetes en $directory_download_apps..."
    if [ -d "$directory_download_apps" ]; then
        shopt -s nullglob
        for archivo in "$directory_download_apps"/*; do
            if [ -f "$archivo" ]; then
                unzip_package "$archivo"
            fi
        done
        shopt -u nullglob
        echo "✅ Todos los paquetes han sido procesados."
    else
        echo "⚠️ La carpeta de descargas no existe, saltando extracción."
    fi
}

apps=(
    "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz"
    "https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-gnu.zip"
    "https://gitlab.com/irbinr1/fuentesnerdfonts.git"
)

path_repo="${XDG_DOWNLOAD_DIR:-$HOME/MisDescargas}/GitRepos"
directory_download_apps="${XDG_DOWNLOAD_DIR:-$HOME/MisDescargas}/AppsDownloaded"
