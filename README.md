# slnk-preset

[slnk](https://github.com/AkitoYamashita/slnk) の `slnk preset` で利用する公開ツールプリセット（L2）です。  
事前に `slnk bootstrap` で `jq`・`yq`・`task`・`mise` を導入した環境を前提としています。

## 含まれるツール

### 基本セット（`default` で初期チェック済み）

`task` / `task default` は全ツールの選択画面を開きます。基本セット（下表）と Docker はチェック済み、その他の追加ツールは未チェックです。
Windows でも Docker はチェック済みで、未導入なら `winget` で Docker Desktop を導入します。既に導入済みならスキップします。
上下キー（または `j` / `k`）で移動、Space で切替、`a` で全選択・全解除、Enter で実行、`q` / Esc で中止します。
一覧はページ表示で、上下移動するとページも切り替わります。非対話環境では個別の `install:<tool>` を使用してください。

| ツール | 導入方式 |
| --- | --- |
| `curl` / `wget` / `tree` | OS パッケージ管理 / `brew` / `winget` |
| `git` / `vim` / `tmux` / `htop` / `rsync` / `make` | Ubuntu・Debian の `apt-get` / macOS の `brew`。Windows の自動導入は未対応 |
| `rustup` | Linux・macOS の公式インストーラー。stable Rust / Cargo を minimal profile で導入。Windows の自動導入は未対応 |
| `cargo-make` | Linux・macOS の `cargo install --locked cargo-make`（`cargo make` と `makers`）。Windows の自動導入は未対応 |
| `makers` | GitHub Releases から取得（`slnk` + `jq`） |
| `dasel` | `mise install-into` |
| `micro` | `mise install-into` |
| `herdr` | `mise install-into` |
| `herdr-core` (`hc`) | 公式インストーラー（`releases.herdr.dev/core`、既定は公式配置先） |
| `python` | `mise install-into`（`.python-runtime` + `python`/`python3` シムまたはリンク） |
| `tailscale` | 公式インストーラー / `winget` / `brew` + 未ログイン時は `tailscale up`（Linux は `--ssh`） |

### 追加セット（`extra` / 個別タスク）

`task extra` では従来どおり全項目が未チェックです。Docker は `task default` では初期チェック済みです。

| ツール | 導入方式 |
| --- | --- |
| `awscli` | Linux 公式 zip / `brew` / `winget` |
| `gcloud` | Linux 公式アーカイブ / `brew` / `winget` |
| `docker` | Linux `get.docker.com` / `brew --cask` / `winget` |
| `rustdesk` | `winget` / `brew --cask`（Windows・macOS のみ） |

CLI ツールの既定配置先は `~/bin` です。既に配置先または PATH 上に存在するツールはスキップします。  
OS パッケージは OS 管理の配置先、Rust 関連は `${CARGO_HOME:-$HOME/.cargo}` を使用し、`INSTALL_DIR` の対象外です。
`rustup` はシェル設定を変更しないため、利用時は `$HOME/.cargo/bin`（`CARGO_HOME` 指定時はその `bin`）を PATH に追加してください。
選択画面からの導入順は `rustup` → `cargo-make` → `makers` です。個別の `install:cargo-make` には利用可能な Cargo が必要です。
Ubuntu・Debian では `cargo-make` のコンパイル用に `build-essential` も導入します。macOS は C コンパイラーなどのビルド環境が必要です。
`makers` は従来の単体バイナリ導入として残しています。`cargo-make` が導入した `makers` が PATH にあれば重複導入しません。
新規ツールの未対応 OS では `[SKIP]` と理由を表示して続行します。対応 OS でのダウンロード・インストール失敗はエラーで停止します。

Tailscale は環境変数 `TAILSCALE_AUTHKEY` を設定して実行すると非対話ログイン（`--auth-key`）、未設定時は通常のブラウザ認証（`tailscale up`）を行います。

## 使い方

```sh
# 全ツールを選んで導入（基本セットはチェック済み）
slnk preset

# 追加ツールをチェックボックスで選んで導入
slnk preset --task extra

# 特定ツールだけ導入
slnk preset --task install:docker

# Rust ツールチェーン、続けて cargo-make を個別導入
slnk preset --task install:rustup
slnk preset --task install:cargo-make
```

展開済みの `.preset/` 内で `task --list` を実行すると利用可能なタスク一覧を確認できます。  
配置先を変更したい場合は `task INSTALL_DIR=/path/to/bin` のように指定してください。  
各 `scripts/setup_<tool>.{sh,ps1}` は単体で直接実行することもできます。

## カスタマイズ

このリポジトリをフォークまたは参考に独自の `Taskfile.yml` を作成し、次のように指定して利用できます。

```sh
slnk preset --repo <owner>/<repo> --branch <branch>
```
