# slnk-preset

[slnk](https://github.com/AkitoYamashita/slnk) の `slnk preset` で利用する公開ツールプリセット（L2）です。  
事前に `slnk bootstrap` で `jq`・`yq`・`task`・`mise` を導入した環境を前提としています。

## 含まれるツール

### 選択画面

`task` / `task default` は全ツールの選択画面を開きます。未導入かつ導入可能なツールのうち、下表の「初期選択」が ON のものはチェック済みで始まります。
`task extra` は `awscli`・`gcloud`・`terraform`・`docker`・`rustdesk`・`opencode`・`ffmpeg` の7つだけを表示し、すべて未チェックで始まります。

各行は `現在 -> 実行後` の形式で表示します（`[x]` 導入済み、`[ ]` 未導入、`[-]` このOSでは自動導入未対応）。
導入済み（`[x] -> [x]`）と未対応（`[-] -> [-]`）は切替不可で実行対象外になり、導入済みだが現在の PATH 外にあるものは説明末尾に `(off PATH)` を付記します。

上下キー（または `j` / `k`）で移動、Space で切替、`a` で導入可能な項目の全選択・全解除、Enter で実行、`q` / Esc で中止します。
一覧はメニュー起動時の端末の高さに合わせ、収まれば全項目を一度に表示します。収まらない場合だけページ表示になり、上下移動でページが切り替わります。
端末の高さを変えた場合はメニューを開き直してください。非対話環境では個別の `install:<tool>` を使用してください。

### ツール・OS対応一覧

この表は**このプリセットの自動導入処理**の対応状況です。各ツール自体の対応OSや、実機での動作保証を示すものではありません。
「未対応」は理由を表示してスキップします。既存コマンドがあれば導入を省略します（Tailscale の接続処理は後述）。

| ツール／タスク名 | 用途 | 初期選択 | Ubuntu / Debian | macOS | Windows |
| --- | --- | :---: | --- | --- | --- |
| `curl` | HTTP通信・ダウンロード | ON | apt | brew | winget |
| `wget` | ファイルのダウンロード | ON | apt | brew | winget |
| `git` | バージョン管理 | ON | apt | brew | winget（Git for Windows / Git Bash） |
| `vim` | テキスト編集 | ON | apt | brew | **未対応** |
| `tmux` | 端末の分割・セッション維持 | ON | apt | brew | **未対応** |
| `htop` | プロセスの監視 | ON | apt | brew | **未対応** |
| `tree` | ディレクトリのツリー表示 | ON | apt | brew | OS標準の `tree.com` を確認のみ |
| `make` | Makefileの実行 | ON | apt | brew | **未対応** |
| `rustup` | Rust・Cargoの導入と管理 | ON | 公式インストーラー | 公式インストーラー | **未対応** |
| `cargo-make` | `cargo make` と `makers` の導入 | ON | Cargoでビルド | Cargoでビルド | **未対応** |
| `makers` | cargo-makeの単体実行コマンド | ON | 配布バイナリ（x86_64のみ） | 配布バイナリ（Intel / Apple Silicon） | 配布バイナリ（x64のみ） |
| `dasel` | JSON・YAMLなどのデータ操作 | ON | mise | mise | mise |
| `micro` | テキスト編集 | ON | mise | mise | mise |
| `herdr` | herdr CLI | ON | mise | mise | mise |
| `herdr-core` | herdr-core / `hc` | ON | 公式インストーラー（x86_64 / ARM64） | 公式インストーラー（Intel / Apple Silicon） | 公式インストーラー（x64のみ） |
| `python` | Python / python3の実行環境 | ON | mise | mise | mise |
| `rclone` | リモート・クラウドファイル同期 | ON | mise | mise | mise |
| `tailscale` | VPN接続 | ON | 公式インストーラー | brew cask | winget |
| `docker` | コンテナ実行環境 | ON | 公式インストーラー | Docker Desktop（brew cask） | Docker Desktop（winget） |
| `awscli` | AWSのCLI操作 | OFF | 公式zip（x86_64 / ARM64） | brew | winget |
| `gcloud` | Google CloudのCLI操作 | OFF | 公式アーカイブ（x86_64 / ARM64） | brew cask | winget |
| `terraform` | インフラ構成管理（IaC） | OFF | mise | mise | mise |
| `rustdesk` | リモートデスクトップ | OFF | **未対応** | brew cask | winget |
| `opencode` | AIコーディングエージェントCLI | OFF | mise | mise | mise |
| `ffmpeg` | 音声・動画の変換・結合 | OFF | apt | brew | winget |

- **WindowsのDockerはスキップ対象ではありません。** 未導入ならDocker Desktopを導入し、導入済みならスキップします。
- Windowsで未対応の6ツールは、自動でWSLやビルド環境を導入しません。手動導入するか、Ubuntu / WSL側でLinux用スクリプトを使用してください。
- `apt` は `apt-get` を使用し、管理者権限（root / sudo）が必要です。`brew` / `winget` / `mise` は事前に利用可能な環境が必要です。
- `mise` 経由のツールは、miseと各ツールの配布対象OS・CPUに依存します。Linux ARMv6ではmiseがない場合にスキップします。
- `makers` のLinux ARM版はスキップします。Windowsのx64以外はエラーになります。`herdr-core`・`awscli`・`gcloud` のLinux用スクリプトは対象外CPUでスキップします。
- `tree.com` がないWindowsではエラーになります。導入元ツールの不足や、対応OSでのダウンロード・インストール失敗も原則エラーで停止します。
- `jq`・`yq`・`task`・`mise` はこの選択画面の対象外で、先に `slnk bootstrap` で導入する前提です。

### 配置先と導入条件

CLI ツールの既定配置先は `~/.local/bin` です。既に配置先または PATH 上に存在するツールはスキップします。  
OS パッケージは OS 管理の配置先、Rust 関連は `${CARGO_HOME:-$HOME/.cargo}` を使用し、`INSTALL_DIR` の対象外です。
`rustup` は stable Rust / Cargo を minimal profile で導入します。シェル設定を変更しないため、利用時は `$HOME/.cargo/bin`（`CARGO_HOME` 指定時はその `bin`）を PATH に追加してください。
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
