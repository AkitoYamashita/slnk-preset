#!/usr/bin/env bash
# 個別実行: bash ./setup_tailscale.sh
# 未導入なら公式経路でインストールし、未ログインなら tailscale up を実行する。
# 非対話ログインする場合は環境変数 TAILSCALE_AUTHKEY を設定して実行する。
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
os_name=$(uname -s)

find_tailscale() {
    local found
    found=$(command -v tailscale || true)
    if [[ -n "$found" ]]; then
        printf '%s\n' "$found"
        return 0
    fi
    if [[ "$os_name" == Darwin && -x /Applications/Tailscale.app/Contents/MacOS/Tailscale ]]; then
        printf '%s\n' /Applications/Tailscale.app/Contents/MacOS/Tailscale
        return 0
    fi
    return 1
}

find_slnk() {
    local candidate
    for candidate in "$script_dir/../../slnk" "$script_dir/../slnk" "$(command -v slnk || true)"; do
        if [[ -n "$candidate" && -x "$candidate" ]]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done
    return 1
}

ts_bin=$(find_tailscale || true)

if [[ -z "$ts_bin" ]]; then
    case "$os_name" in
        Linux)
            work=$(mktemp -d)
            trap 'rm -rf -- "$work"' EXIT
            if command -v curl >/dev/null 2>&1; then
                curl -fsSL https://tailscale.com/install.sh -o "$work/install.sh"
            elif slnk_bin=$(find_slnk); then
                "$slnk_bin" download https://tailscale.com/install.sh --output "$work/install.sh"
            else
                echo 'curl or slnk is required to download the Tailscale installer.' >&2
                exit 1
            fi
            sh "$work/install.sh"
            ts_bin=$(find_tailscale || true)
            ;;
        Darwin)
            if command -v brew >/dev/null 2>&1; then
                brew install --cask tailscale
                open -a Tailscale || true
                ts_bin=$(find_tailscale || true)
            else
                echo 'Homebrew not found. Install Tailscale from https://tailscale.com/download/mac' >&2
                exit 1
            fi
            ;;
        *)
            printf 'Unsupported OS for setup_tailscale.sh: %s\n' "$os_name" >&2
            exit 1
            ;;
    esac
    [[ -n "$ts_bin" ]] || { echo 'tailscale command not found after installation.' >&2; exit 1; }
    printf '[OK] installed: %s\n' "$ts_bin"
else
    printf '[SKIP] tailscale already installed: %s\n' "$ts_bin"
fi

status_json=$("$ts_bin" status --json 2>/dev/null || true)
if printf '%s' "$status_json" | grep -Eq '"BackendState"[[:space:]]*:[[:space:]]*"Running"'; then
    echo '[SKIP] tailscale already logged in and running'
    exit 0
fi

up_cmd=("$ts_bin" up)
if [[ "$os_name" == Linux ]]; then
    up_cmd+=(--ssh)
    if [[ "$(id -u)" -ne 0 ]] && command -v sudo >/dev/null 2>&1; then
        up_cmd=(sudo "${up_cmd[@]}")
    fi
fi

if [[ -n "${TAILSCALE_AUTHKEY:-}" ]]; then
    "${up_cmd[@]}" --auth-key="$TAILSCALE_AUTHKEY"
else
    "${up_cmd[@]}"
fi
echo '[OK] tailscale connected'
