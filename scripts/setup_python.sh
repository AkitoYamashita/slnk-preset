#!/usr/bin/env bash
# 個別実行: bash ./setup_python.sh "$HOME/.local/bin"
# 配置先・PATHに有効なpython3/pythonがあればSKIP。PATHは変更しない。
set -euo pipefail
install_dir=${1:-"$HOME/.local/bin"}
mkdir -p -- "$install_dir"

is_valid_python() {
    local bin=$1
    [[ -n "$bin" && -x "$bin" ]] || return 1
    "$bin" --version >/dev/null 2>&1
}

for candidate in \
    "$install_dir/python3" \
    "$install_dir/python" \
    "$(command -v python3 || true)" \
    "$(command -v python || true)"; do
    if is_valid_python "$candidate"; then
        printf '[SKIP] python already exists: %s\n' "$candidate"
        exit 0
    fi
done

mise_bin=${2:-"$install_dir/mise"}
if [[ $# -lt 2 && ! -x "$mise_bin" ]]; then mise_bin=$(command -v mise || true); fi
if [[ ! -f "$mise_bin" || ! -x "$mise_bin" ]]; then
    case "$(uname -s)/$(uname -m)" in
        Linux/armv6l)
            printf '[SKIP] python skipped (mise is not supported on %s/%s)\n' "$(uname -s)" "$(uname -m)"
            exit 0
            ;;
    esac
    printf 'mise executable not found: %s\n' "$mise_bin" >&2
    exit 1
fi

runtime_dir="$install_dir/.python-runtime"
if [[ -e "$runtime_dir" ]]; then
    printf 'Runtime directory already exists: %s\n' "$runtime_dir" >&2
    exit 1
fi

work=$(mktemp -d "$install_dir/.python-tmp-XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

"$mise_bin" install-into python@latest "$work/runtime"
binary=$(find "$work/runtime" -type f \( -name python3 -o -name python \) -perm -111 | head -n 1 || true)
[[ -n "$binary" ]] || { echo 'Missing python executable' >&2; exit 1; }
rel_binary=${binary#"$work/runtime/"}

mv -- "$work/runtime" "$runtime_dir"
ln -s ".python-runtime/$rel_binary" "$install_dir/python3"
ln -s ".python-runtime/$rel_binary" "$install_dir/python"
printf '[OK] installed: %s/python3 (and python)\n' "$install_dir"
