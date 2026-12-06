# slnk-preset

[slnk](https://github.com/AkitoYamashita/slnk) の `slnk preset` で利用する公開ツールプリセット（L2）です。  
事前に `slnk bootstrap` で `jq`・`yq`・`task`・`mise` を導入した環境を前提としています。

## 含まれるツール

### 基本セット（`default`）

| ツール | 導入方式 |
| --- | --- |
| `curl` / `wget` / `tree` | OS パッケージ管理 / `brew` / `winget` |
| `makers` | GitHub Releases から取得（`slnk` + `jq`） |
| `dasel` | `mise install-into` |
| `micro` | `mise install-into` |
| `herdr` | `mise install-into` |
| `herdr-core` (`hc`) | 公式インストーラー（`releases.herdr.dev/core`、既定は公式配置先） |
| `python` | `mise install-into`（`.python-runtime` + `python`/`python3` シムまたはリンク） |
| `tailscale` | 公式インストーラー / `winget` / `brew` + 未ログイン時は `tailscale up`（Linux は `--ssh`） |

### 追加セット（`extra` / 個別タスク）

| ツール | 導入方式 |
| --- | --- |
| `awscli` | Linux 公式 zip / `brew` / `winget` |
| `gcloud` | Linux 公式アーカイブ / `brew` / `winget` |
| `docker` | Linux `get.docker.com` / `brew --cask` / `winget` |
| `rustdesk` | `winget` / `brew --cask`（Windows・macOS のみ） |

CLI ツールの既定配置先は `~/bin` です。既に配置先または PATH 上に存在するツールはスキップします。  
Tailscale は環境変数 `TAILSCALE_AUTHKEY` を設定して実行すると非対話ログイン（`--auth-key`）、未設定時は通常のブラウザ認証（`tailscale up`）を行います。

## 使い方

```sh
# 基本セットを一括導入（default タスク）
slnk preset

# 追加ツールをチェックボックスで選んで導入
slnk preset --task extra

# 特定ツールだけ導入
slnk preset --task install:docker
```

展開済みの `.preset/` 内で `task --list` を実行すると利用可能なタスク一覧を確認できます。  
配置先を変更したい場合は `task INSTALL_DIR=/path/to/bin` のように指定してください。  
各 `scripts/setup_<tool>.{sh,ps1}` は単体で直接実行することもできます。

## カスタマイズ

このリポジトリをフォークまたは参考に独自の `Taskfile.yml` を作成し、次のように指定して利用できます。

```sh
slnk preset --repo <owner>/<repo> --branch <branch>
```
