#!/bin/bash

SCRIPTS_DIR="$(dirname "$0")/scripts"

# source "$SCRIPTS_DIR/debian.sh" && echo "✓ debian.sh [OK]" || echo "✗ debian.sh [FALLÓ]"
bash "$SCRIPTS_DIR/debian.sh" && echo "✓ debian.sh [OK]" || echo "✗ debian.sh [FALLÓ]"
