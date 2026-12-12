#!/usr/bin/env bash
# 個別実行: bash ./setup_docker.sh
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

if found=$(command -v docker 2>/dev/null); then
    printf '[SKIP] docker already exists: %s\n' "$found"
    exit 0
fi
if [[ "$(uname -s)" == Darwin && -d /Applications/Docker.app ]]; then
    echo '[SKIP] docker already exists: /Applications/Docker.app'
    exit 0
fi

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

case "$(uname -s)" in
    Linux)
        work=$(mktemp -d)
        trap 'rm -rf -- "$work"' EXIT
        if command -v curl >/dev/null 2>&1; then
            curl -fsSL https://get.docker.com -o "$work/get-docker.sh"
        elif slnk_bin=$(find_slnk); then
            "$slnk_bin" download https://get.docker.com --output "$work/get-docker.sh"
        else
            echo 'curl or slnk is required to download the Docker installer.' >&2
            exit 1
        fi
        if [[ "$(id -u)" -ne 0 ]] && command -v sudo >/dev/null 2>&1; then
            sudo sh "$work/get-docker.sh"
            if [[ -n "${USER:-}" ]]; then
                sudo usermod -aG docker "$USER" || true
                echo '[NOTE] Re-login to apply docker group membership.'
            fi
        else
            sh "$work/get-docker.sh"
        fi
        echo '[OK] installed: docker'
        ;;
    Darwin)
        if command -v brew >/dev/null 2>&1; then
            brew install --cask docker
            echo '[OK] installed: docker (Docker Desktop)'
        else
            echo 'Homebrew not found. Install Docker Desktop from https://www.docker.com/products/docker-desktop/' >&2
            exit 1
        fi
        ;;
    *)
        printf 'Unsupported OS: %s\n' "$(uname -s)" >&2
        exit 1
        ;;
esac
