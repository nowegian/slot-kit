#!/bin/bash
# Build one game from a theme folder:   ./build.sh themes/frostfang
# Output goes to dist/<theme>/ : index.html (desktop, sends phones to mobile.html), mobile.html, img/, audio/
set -e
cd "$(dirname "$0")"
THEME="${1:?usage: ./build.sh themes/<name>}"
python3 tools/build.py "$THEME"
