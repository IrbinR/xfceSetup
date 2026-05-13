#!/bin/bash

set -e
set -o pipefail

LOG_LINUX="$HOME/.local/share/linuxLog"
LOGFILE_LINUX="$LOG_LINUX/linux.log"
if [[ ! -d "$LOG_LINUX" ]]; then
    mkdir -p "$LOG_LINUX"
    touch "$LOGFILE_LINUX"
fi

if [[ -s "$LOGFILE_LINUX" ]]; then
    LINUX=$(tail -n 1 $LOGFILE_LINUX)
else
    while [[ true ]]; do
        clear
        cat <<EOF
┏╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍┓
╏ Elija el tipo de linux que pertenece su distribución,    ╏
╏ por ejemplo si su distribución es ubuntu, linux mint,    ╏
╏ kubuntu, etc., esto deriva de debian por lo cual su      ╏
╏ opción recomendada sera el número "1" y así sera con     ╏
╏ las demás opciones.                                      ╏
┗╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍╍┛

╔══════════════════════════════════════════════════════════╗
║                     Instalador XFCE                      ║
╚══════════════════════════════════════════════════════════╝
┌──────────────────────────────────────────────────────────┐
  1. Debian                                                
  2. Archlinux                                             
  3. Fedora                                                
  4. Salir                                                 
└──────────────────────────────────────────────────────────┘
EOF
        read -p "Elija una opción: " OPTION

        case "$OPTION" in
        1)
            LINUX="debian"
            break
            ;;
        2)
            LINUX="archlinux"
            break
            ;;
        3)
            LINUX="fedora"
            break
            ;;
        4)
            echo "─[ Saliendo del programa ]────────────────────────────────────────────"
            rm -rf "$LOG_LINUX"
            exit 0
            ;;
        *)
            echo -e "\n[!] Opción no válida. Intente de nuevo."
            sleep 1.5
            ;;
        esac
    done
    printf "$LINUX\n" >>$LOGFILE_LINUX
fi

SCRIPTS_DIR="$(dirname "$0")/scripts"

case "$LINUX" in
"debian")
    source "$SCRIPTS_DIR/debian.sh" && echo "✓ debian.sh [OK]" || echo "✗ debian.sh [FALLÓ]"
    ;;
"archlinux")
    source "$SCRIPTS_DIR/archlinux.sh" && echo "✓ archlinux.sh [OK]" || echo "✗ archlinux.sh [FALLÓ]"
    ;;
*)
    source "$SCRIPTS_DIR/fedora.sh" && echo "✓ fedora.sh [OK]" || echo "✗ fedora.sh [FALLÓ]"
    ;;
esac
