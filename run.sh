#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ -f ../tools.sh && -d "$HOME/.local/share/ece447-tools/usr" ]]; then
    source ../tools.sh
    export ECE_IVL="$lib/ivl"
elif [[ -d "$HOME/.local/share/ece447-tools/usr" ]]; then
    export PATH="$HOME/.local/share/ece447-tools/usr/bin:$PATH"
    export ECE_IVL="$HOME/.local/share/ece447-tools/usr/lib/x86_64-linux-gnu/ivl"
fi
python3 scripts/regress.py "$@"
