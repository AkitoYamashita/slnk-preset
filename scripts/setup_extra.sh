#!/usr/bin/env bash
# 個別実行: bash ./setup_extra.sh "$HOME/.local/bin"
# チェックボックス形式でツールを選択して導入する。
set -euo pipefail

install_dir=${1:-}
mode=${2:-extra}
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

if [[ ! -t 0 || ! -t 1 ]]; then
    echo "Interactive terminal required. Run 'slnk preset --task install:<tool>' directly." >&2
    exit 1
fi

effective_install_dir=${install_dir:-"$HOME/.local/bin"}
cargo_home=${CARGO_HOME:-"$HOME/.cargo"}
uname_s=$(uname -s)
uname_m=$(uname -m)
has_mise=1
if [[ "$uname_s/$uname_m" == "Linux/armv6l" ]] && [[ ! -x "$effective_install_dir/mise" ]] && ! command -v mise >/dev/null 2>&1; then
    has_mise=0
fi

detect_tool_status() {
    local tool=$1 on_path=0 off_path=0 supported=1
    case "$tool" in
        curl|wget|git|vim|tmux|htop|tree|make)
            if command -v "$tool" >/dev/null 2>&1; then on_path=1; fi
            ;;
        rustup)
            if command -v rustup >/dev/null 2>&1; then on_path=1
            elif [[ -x "$cargo_home/bin/rustup" ]]; then off_path=1
            fi
            case "$uname_s" in Linux|Darwin) ;; *) supported=0 ;; esac
            ;;
        cargo-make)
            if command -v cargo-make >/dev/null 2>&1; then on_path=1
            elif [[ -x "$cargo_home/bin/cargo-make" ]]; then off_path=1
            fi
            case "$uname_s" in Linux|Darwin) ;; *) supported=0 ;; esac
            ;;
        makers)
            if command -v makers >/dev/null 2>&1; then on_path=1
            elif [[ -e "$effective_install_dir/makers" || -L "$effective_install_dir/makers" || -x "$cargo_home/bin/makers" ]]; then off_path=1
            fi
            case "$uname_s/$uname_m" in
                Linux/aarch64|Linux/arm64|Linux/armv6l|Linux/armv7l) supported=0 ;;
            esac
            ;;
        dasel|micro|herdr|rclone|terraform)
            if command -v "$tool" >/dev/null 2>&1; then on_path=1
            elif [[ -e "$effective_install_dir/$tool" || -L "$effective_install_dir/$tool" ]]; then off_path=1
            fi
            if [[ $has_mise -eq 0 ]]; then supported=0; fi
            ;;
        herdr-core)
            if command -v herdr-core >/dev/null 2>&1; then on_path=1
            elif [[ -x "$effective_install_dir/herdr-core" || -x "$HOME/.local/bin/herdr-core" ]]; then off_path=1
            fi
            case "$uname_s/$uname_m" in
                Linux/x86_64|Linux/amd64|Linux/aarch64|Linux/arm64|Darwin/x86_64|Darwin/amd64|Darwin/arm64|Darwin/aarch64) ;;
                *) supported=0 ;;
            esac
            ;;
        python)
            if command -v python3 >/dev/null 2>&1 || command -v python >/dev/null 2>&1; then on_path=1
            elif [[ -x "$effective_install_dir/python3" || -x "$effective_install_dir/python" ]]; then off_path=1
            fi
            if [[ $has_mise -eq 0 ]]; then supported=0; fi
            ;;
        tailscale)
            if command -v tailscale >/dev/null 2>&1; then on_path=1
            elif [[ "$uname_s" == Darwin && -d /Applications/Tailscale.app ]]; then off_path=1
            fi
            ;;
        docker)
            if command -v docker >/dev/null 2>&1; then on_path=1
            elif [[ "$uname_s" == Darwin && -d /Applications/Docker.app ]]; then off_path=1
            fi
            ;;
        awscli)
            if command -v aws >/dev/null 2>&1; then on_path=1
            elif [[ -x "$effective_install_dir/aws" ]]; then off_path=1
            fi
            if [[ "$uname_s" == Linux ]]; then
                case "$uname_m" in x86_64|amd64|aarch64|arm64) ;; *) supported=0 ;; esac
            fi
            ;;
        gcloud)
            if command -v gcloud >/dev/null 2>&1; then on_path=1
            elif [[ -x "$effective_install_dir/gcloud" || -x "$HOME/google-cloud-sdk/bin/gcloud" ]]; then off_path=1
            fi
            if [[ "$uname_s" == Linux ]]; then
                case "$uname_m" in x86_64|amd64|aarch64|arm64) ;; *) supported=0 ;; esac
            fi
            ;;
        rustdesk)
            if command -v rustdesk >/dev/null 2>&1; then on_path=1
            elif [[ "$uname_s" == Darwin && -d /Applications/RustDesk.app ]]; then off_path=1
            fi
            if [[ "$uname_s" != Darwin ]]; then supported=0; fi
            ;;
    esac

    if [[ $on_path -eq 1 ]]; then
        printf 'installed\n'
    elif [[ $off_path -eq 1 ]]; then
        printf 'installed_off_path\n'
    elif [[ $supported -eq 0 ]]; then
        printf 'unsupported\n'
    else
        printf 'missing\n'
    fi
}

items=(awscli gcloud terraform docker rustdesk)
descs=(
    "AWS CLI v2"
    "Google Cloud CLI"
    "Terraform (IaC)"
    "Docker / Docker Desktop"
    "RustDesk"
)
selected=(0 0 0 0 0)
case "$mode" in
    default)
        items=(curl wget git vim tmux htop tree make rustup cargo-make makers dasel micro herdr herdr-core python rclone tailscale "${items[@]}")
        descs=("HTTP client" "Downloader" "Version control" "Editor" "Terminal multiplexer" "Process viewer" "Directory tree" "Makefile runner" "Rust toolchain" "cargo make + makers" "Standalone makers" "Data converter" "Editor" "herdr" "herdr-core" "Python / python3" "Remote file sync" "Tailscale" "${descs[@]}")
        selected=(1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 0 0 0 1 0)
        ;;
    extra) ;;
    *) echo "Unknown menu mode: $mode" >&2; exit 2 ;;
esac

count=${#items[@]}
states=()
for ((i=0; i<count; i++)); do
    status=$(detect_tool_status "${items[$i]}")
    if [[ "$status" == installed_off_path ]]; then
        states+=(installed)
        descs[$i]="${descs[$i]} (off PATH)"
    else
        states+=("$status")
    fi
    if [[ "${states[$i]}" != missing ]]; then
        selected[$i]=0
    fi
done

cursor=0
preset_root=$(cd -- "$script_dir/.." && pwd)
preset_version=''
if [[ -f "$preset_root/VERSION" ]]; then
    preset_version=$(tr -d '[:space:]' < "$preset_root/VERSION")
    preset_version=${preset_version#v}
fi
# Read the terminal size when opening the menu; reserve space for the title,
# controls, legend, footer and cursor. Fall back to LINES, then a conventional 24-line terminal.
terminal_height=${LINES:-24}
terminal_size=$(stty size 2>/dev/null || true)
if [[ "$terminal_size" =~ ^([0-9]+)[[:space:]]+[0-9]+$ ]] && (( BASH_REMATCH[1] > 0 )); then
    terminal_height=${BASH_REMATCH[1]}
fi
if [[ ! "$terminal_height" =~ ^[1-9][0-9]*$ ]]; then terminal_height=24; fi
page_size=$((terminal_height - 6))
if ((page_size < 1)); then page_size=1; fi
rows=$(( count < page_size ? count : page_size ))

cleanup() {
    printf '\033[?25h'
}
trap cleanup EXIT

printf '\033[?25l'
if [[ -n "$preset_version" ]]; then
    printf 'slnk-preset v%s (%s)\n' "$preset_version" "$mode"
else
    printf 'slnk-preset (%s)\n' "$mode"
fi
echo 'Up/Down or j/k: move; Space: toggle; a: all; Enter: run; q: cancel'
echo 'Legend: [x] installed  [ ] not installed  [-] unsupported (before -> after)'

render() {
    local i before after pointer row start=$(( cursor / page_size * page_size )) to_install=0
    for ((i=0; i<count; i++)); do
        if [[ "${states[$i]}" == missing && ${selected[$i]} -eq 1 ]]; then
            to_install=$((to_install + 1))
        fi
    done
    for ((row=0; row<rows; row++)); do
        i=$((start + row))
        if ((i >= count)); then printf '\033[2K\n'; continue; fi
        if [[ $i -eq $cursor ]]; then pointer='>'; else pointer=' '; fi
        case "${states[$i]}" in
            installed)   before='x'; after='x' ;;
            unsupported) before='-'; after='-' ;;
            *)
                before=' '
                if [[ ${selected[$i]} -eq 1 ]]; then after='x'; else after=' '; fi
                ;;
        esac
        printf '\033[2K  %s [%s] -> [%s] %-10s - %s\n' "$pointer" "$before" "$after" "${items[$i]}" "${descs[$i]}"
    done
    if ((count > page_size)); then
        printf '\033[2K  Page %d/%d (%d to install)\n' "$((cursor / page_size + 1))" "$(((count + page_size - 1) / page_size))" "$to_install"
    else
        printf '\033[2K  %d tools (%d to install)\n' "$count" "$to_install"
    fi
}

render

while true; do
    if ! IFS= read -rsn1 key; then echo 'Cancelled (input closed).'; exit 0; fi
    if [[ "$key" == $'\x1b' ]]; then
        IFS= read -rsn1 -t 0.05 k1 || k1=''
        if [[ "$k1" == '[' ]]; then
            IFS= read -rsn1 -t 0.05 k2 || k2=''
            case "$k2" in
                A) cursor=$(( (cursor - 1 + count) % count )) ;;
                B) cursor=$(( (cursor + 1) % count )) ;;
            esac
        else
            echo 'Cancelled.'
            exit 0
        fi
    elif [[ "$key" == '' ]]; then
        break
    elif [[ "$key" == ' ' ]]; then
        if [[ "${states[$cursor]}" == missing ]]; then
            selected[$cursor]=$(( 1 - selected[$cursor] ))
        fi
    elif [[ "$key" == 'k' ]]; then
        cursor=$(( (cursor - 1 + count) % count ))
    elif [[ "$key" == 'j' ]]; then
        cursor=$(( (cursor + 1) % count ))
    elif [[ "$key" == 'a' || "$key" == 'A' ]]; then
        all_on=1
        for ((i=0; i<count; i++)); do
            if [[ "${states[$i]}" == missing && ${selected[$i]} -eq 0 ]]; then all_on=0; break; fi
        done
        new_val=$(( 1 - all_on ))
        for ((i=0; i<count; i++)); do
            if [[ "${states[$i]}" == missing ]]; then selected[$i]=$new_val; fi
        done
    elif [[ "$key" == 'q' || "$key" == 'Q' ]]; then
        echo 'Cancelled.'
        exit 0
    fi
    printf '\033[%dA' "$((rows + 1))"
    render
done

printf '\033[?25h'

chosen=()
for ((i=0; i<count; i++)); do
    if [[ "${states[$i]}" == missing && ${selected[$i]} -eq 1 ]]; then
        chosen+=("${items[$i]}")
    fi
done

if [[ ${#chosen[@]} -eq 0 ]]; then
    echo 'No tools selected to install.'
    exit 0
fi

# Make a freshly installed Rust toolchain visible to later installers.
export PATH="${CARGO_HOME:-$HOME/.cargo}/bin:$PATH"
for tool in "${chosen[@]}"; do
    printf '\n=== Installing %s ===\n' "$tool"
    case "$tool" in
        makers|dasel|micro|herdr|herdr-core|python|rclone|awscli|gcloud|terraform)
            args=()
            if [[ -n "$install_dir" ]]; then args+=("$install_dir"); fi
            bash "$script_dir/setup_${tool//-/_}.sh" "${args[@]}"
            ;;
        *)
            bash "$script_dir/setup_${tool//-/_}.sh"
            ;;
    esac
done
