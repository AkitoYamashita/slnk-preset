#!/usr/bin/env bash
# Install both cargo-make (cargo make) and makers; never force an overwrite.
set -euo pipefail
cargo_home=${CARGO_HOME:-"$HOME/.cargo"}
export PATH="$cargo_home/bin:$PATH"
if found=$(command -v cargo-make 2>/dev/null); then
    printf '[SKIP] cargo-make already exists: %s\n' "$found"
    exit 0
fi
case "$(uname -s)" in
    Linux|Darwin) ;;
    *) echo '[SKIP] cargo-make: automatic installation supports Linux/macOS only.'; exit 0 ;;
esac
command -v cargo >/dev/null 2>&1 || { echo 'cargo is required. Run install:rustup first.' >&2; exit 1; }
cargo --version >/dev/null
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
if [[ "$(uname -s)" == Linux ]] && command -v apt-get >/dev/null 2>&1; then
    bash "$script_dir/setup_package.sh" build-essential
elif ! command -v cc >/dev/null 2>&1; then
    echo 'A C compiler/linker is required; install the OS build tools first.' >&2
    exit 1
fi
cargo install --locked --root "$cargo_home" cargo-make
# Cargo plugins receive the subcommand name as their first argument.
"$cargo_home/bin/cargo-make" make --version
printf '[OK] installed cargo-make and makers. Add %s/bin to PATH.\n' "$cargo_home"
