_bit_win_local="$(wslpath -u "$(cmd.exe /c "echo %LOCALAPPDATA%" 2>/dev/null | tr -d '\r')" 2>/dev/null)/bit-cli/target.txt"
if [[ -f "$_bit_win_local" ]]; then
    _bit_raw="$(tr -d '\r\n' < "$_bit_win_local")"
    rm -f "$_bit_win_local"
    _bit_norm="${_bit_raw//\\//}"
    _bit_lower="${_bit_norm,,}"
    if [[ "$_bit_lower" == d:/debian-home* ]]; then
        _bit_t="$HOME${_bit_norm:14}"
    elif [[ "$_bit_lower" == //wsl.localhost/debian/home/pbin* ]]; then
        _bit_t="$HOME${_bit_norm:33}"
    elif [[ "$_bit_lower" == //wsl$/debian/home/pbin* ]]; then
        _bit_t="$HOME${_bit_norm:25}"
    elif [[ "$_bit_lower" == d:/wsl* ]]; then
        _bit_t="$HOME"
    else
        _bit_t="$(wslpath -u "$_bit_raw" 2>/dev/null || true)"
    fi
    [[ -n "$_bit_t" ]] && cd "$_bit_t" 2>/dev/null || true
    unset _bit_raw _bit_norm _bit_lower _bit_t
fi
unset _bit_win_local

_BIT_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
_BIT_CORE="$_BIT_ROOT/bin/bit-core"

bit() {
    if [[ $# -eq 1 ]]; then
        local _bit_path
        _bit_path="$("$_BIT_CORE" __path__ "$1")" && {
            cd -- "$_bit_path"
            return
        }
    fi
    if [[ $# -ge 2 && ( "$2" == d || "$2" == cd ) ]]; then
        local _bit_path
        _bit_path="$("$_BIT_CORE" __path__ "$1")" || return 1
        cd -- "$_bit_path"
        return
    fi
    "$_BIT_CORE" "$@"
}

_bit_complete() {
    local cur="${COMP_WORDS[COMP_CWORD]}" candidate
    local -a candidates=()
    COMPREPLY=()
    mapfile -t candidates < <("$_BIT_CORE" __complete__ "${COMP_WORDS[@]:1}" 2>/dev/null)
    if (( COMP_CWORD == 1 && ${#candidates[@]} == 0 )); then
        candidates=(help version update upgrade uninstall scenario s -s edit -e -h --help -v --version)
    fi
    for candidate in "${candidates[@]}"; do
        [[ "$candidate" == "$cur"* ]] && COMPREPLY+=("$candidate")
    done
}
complete -F _bit_complete bit
