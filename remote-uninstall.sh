#!/usr/bin/env bash
set -euo pipefail
install_dir="${HOME}/.local/share/bit"
if [[ -x "$install_dir/uninstall.sh" ]]; then
    "$install_dir/uninstall.sh" --purge --yes
else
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
    if command -v powershell.exe >/dev/null 2>&1; then
        powershell.exe -NoProfile -Command '$p=@("HKCU:\Software\Classes\Directory\shell\OpenWSL_bit","HKCU:\Software\Classes\Directory\Background\shell\OpenWSL_bit"); foreach($x in $p){Remove-Item $x -Recurse -Force -ErrorAction SilentlyContinue}; Remove-Item (Join-Path $env:LOCALAPPDATA "bit-cli") -Recurse -Force -ErrorAction SilentlyContinue'
        printf '[ok] Removed Windows Explorer context menu\n'
    else
        printf '[ok] Windows Explorer integration not present (not running under WSL)\n'
    fi
    printf '[ok] Default installation directory was already absent\n'
fi
printf "Run 'exec bash' or restart your terminal to unload bit.\n"
