#!/usr/bin/env bash
set -euo pipefail
cargo_home=${CARGO_HOME:-"$HOME/.cargo"}
if found=$(command -v rustup 2>/dev/null); then
    printf '[SKIP] rustup already exists: %s\n' "$found"
    exit 0
elif [[ -x "$cargo_home/bin/rustup" ]]; then
    printf '[SKIP] rustup already exists: %s/bin/rustup\n' "$cargo_home"
    exit 0
fi
case "$(uname -s)" in
    Linux|Darwin) ;;
    *) echo '[SKIP] rustup: automatic installation supports Linux/macOS only.'; exit 0 ;;
esac
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
bash "$script_dir/setup_curl.sh"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
curl --proto '=https' --tlsv1.2 -fsSL https://sh.rustup.rs -o "$work/rustup-init.sh"
sh "$work/rustup-init.sh" -y --profile minimal --default-toolchain stable --no-modify-path
"$cargo_home/bin/rustup" --version
printf '[OK] installed rustup and stable Rust. Add %s/bin to PATH.\n' "$cargo_home"
