#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
file="results/waves/${1:-D11-C}-demo.vcd"
if [[ -s "build/focused/waves/${1:-D11-C}-demo.vcd" && "build/focused/waves/${1:-D11-C}-demo.vcd" -nt "$file" ]]; then
    file="build/focused/waves/${1:-D11-C}-demo.vcd"
fi
if [[ ! -s "$file" ]]; then echo "Run bash run.sh first or choose a file in results/waves"; exit 1; fi
if [[ -d "$HOME/.local/share/ece447-tools/usr" ]]; then
    base="$HOME/.local/share/ece447-tools/usr"
    export LD_LIBRARY_PATH="$base/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export PATH="$base/bin:$PATH"
    export TCL_LIBRARY="$base/share/tcltk/tcl8.6" TK_LIBRARY="$base/share/tcltk/tk8.6"
    export GSETTINGS_SCHEMA_DIR="$base/share/glib-2.0/schemas" GSETTINGS_BACKEND=memory
fi
gtkwave "$file" scripts/waves.gtkw -4 "do_initial_zoom_fit 1" "${@:2}"
