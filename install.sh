#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
mkdir -p "$SCRIPT_DIR/.cache"
chmod 700 "$SCRIPT_DIR/.cache"
if [[ ! -f "$SCRIPT_DIR/win/bit.ico" && -f "$SCRIPT_DIR/bit512.png" ]] && command -v python3 >/dev/null 2>&1; then
    python3 - "$SCRIPT_DIR/bit512.png" "$SCRIPT_DIR/win/bit.ico" <<'PY'
try:
    from PIL import Image
    import sys
    Image.open(sys.argv[1]).save(sys.argv[2], format="ICO")
except Exception:
    pass
PY
fi
if [[ ! -f "$SCRIPT_DIR/.cache/projects.json" ]]; then printf '{}\n' > "$SCRIPT_DIR/.cache/projects.json"; fi
python3 - "$SCRIPT_DIR" "${HOME}/.bashrc" <<'PY'
from pathlib import Path
import sys
root, rc = sys.argv[1:]
path = Path(rc)
text = path.read_text(encoding="utf-8") if path.exists() else ""
start, end = "# >>> bit-cli >>>", "# <<< bit-cli <<<"
while start in text:
    a = text.index(start)
    b = text.find(end, a + len(start))
    if b < 0:
        text = text[:a].rstrip() + "\n"
    else:
        text = text[:a] + text[b + len(end):]
block = f'{start}\nsource "{root}/shell/bit.bash"\n{end}'
path.parent.mkdir(parents=True, exist_ok=True)
path.write_text(text.rstrip() + ("\n\n" if text.strip() else "") + block + "\n", encoding="utf-8")
PY
is_wsl=false
if grep -qi microsoft /proc/version 2>/dev/null || command -v powershell.exe >/dev/null 2>&1; then is_wsl=true; fi
if $is_wsl; then
    with_menu=false
    no_menu=false
    for arg in "$@"; do
        case "$arg" in
            --with-win-menu) with_menu=true ;;
            --no-win-menu) no_menu=true ;;
        esac
    done
    if ! $with_menu && ! $no_menu; then
        reg_key='HKCU\Software\Classes\Directory\shell\OpenWSL_bit'
        reg_present=false
        if command -v reg.exe >/dev/null 2>&1 && reg.exe query "$reg_key" >/dev/null 2>&1; then
            reg_present=true
        fi
        if $reg_present; then
            with_menu=true
        elif [[ -t 0 ]]; then
            read -r -p "Install the Windows context menu? [y/N] " answer
            [[ "$answer" =~ ^[Yy]$ ]] && with_menu=true
        fi
    fi
    if $with_menu; then
        distro="${WSL_DISTRO_NAME:-}"
        if [[ -n "$distro" ]]; then
            powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(wslpath -w "$SCRIPT_DIR/win/install-menu.ps1")" -DistroName "$distro"
        else
            powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$(wslpath -w "$SCRIPT_DIR/win/install-menu.ps1")"
        fi
    fi
fi
printf '[ok] Bash integration installed\n'
printf 'Next: source ~/.bashrc, then run: bit help\n'
