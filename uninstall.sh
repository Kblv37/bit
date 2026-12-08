#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
PURGE=false
YES=false
for arg in "$@"; do
    case "$arg" in
        --purge) PURGE=true ;;
        --yes|-y) YES=true ;;
        *) printf 'Unknown option: %s\nUsage: uninstall.sh [--purge] [--yes]\n' "$arg" >&2; exit 2 ;;
    esac
done
python3 - "${HOME}/.bashrc" <<'PY'
from pathlib import Path
import sys
path = Path(sys.argv[1])
if path.exists():
    text = path.read_text(encoding="utf-8")
    start, end = "# >>> bit-cli >>>", "# <<< bit-cli <<<"
    while start in text:
        a = text.index(start)
        b = text.find(end, a + len(start))
        text = text[:a] + (text[b + len(end):] if b >= 0 else "")
    path.write_text(text, encoding="utf-8")
PY
printf '[ok] Removed ~/.bashrc integration\n'
if command -v powershell.exe >/dev/null 2>&1 && command -v wslpath >/dev/null 2>&1; then
    if [[ -f "$SCRIPT_DIR/win/install-menu.ps1" ]]; then
        powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(wslpath -w "$SCRIPT_DIR/win/install-menu.ps1")" -Uninstall
    fi
    printf '[ok] Removed Windows Explorer context menu\n'
else
    printf '[ok] Windows Explorer integration not present (not running under WSL)\n'
fi
if $PURGE; then
    default_dir="${HOME}/.local/share/bit"
    case "$SCRIPT_DIR/" in
        "$default_dir"/*|"$default_dir/")
            if ! $YES; then
                if [[ -t 0 ]]; then
                    read -r -p "Remove installation directory $SCRIPT_DIR? [y/N] " answer
                    [[ "$answer" =~ ^[Yy]$ ]] || { printf '[skip] Kept repository directory: %s\n' "$SCRIPT_DIR"; exit 0; }
                else
                    printf '[skip] Kept repository directory (pass --yes to purge): %s\n' "$SCRIPT_DIR"
                    exit 0
                fi
            fi
            rm -rf -- "$SCRIPT_DIR"
            printf '[ok] Removed installation directory: %s\n' "$SCRIPT_DIR"
            ;;
        *) printf '[skip] Kept repository directory outside ~/.local/share/bit: %s\n' "$SCRIPT_DIR" ;;
    esac
else
    printf '[ok] Kept repository directory: %s\n' "$SCRIPT_DIR"
fi
