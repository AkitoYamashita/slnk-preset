# slnk-preset

[slnk](https://github.com/AkitoYamashita/slnk) の `slnk preset` で利用する公開ツールプリセットです。  
事前に `slnk bootstrap` で `jq`・`yq`・`task`・`mise` を導入した環境を前提としています。

## 含まれるツール

| ツール | 導入方式 |
| --- | --- |
| `makers` | GitHub Releases から取得（`slnk` + `jq`） |
| `dasel` | `mise install-into` |
| `micro` | `mise install-into` |
| `herdr` | `mise install-into` |

既定の配置先は `~/bin` です。既に配置先または PATH 上に存在するツールはスキップします。

## 使い方

```sh
# 全ツールを一括導入（default タスク）
slnk preset

# 特定ツールだけ導入
slnk preset --task install:micro
```

展開済みの `.preset/` 内で `task --list` を実行すると利用可能なタスク一覧を確認できます。  
配置先を変更したい場合は `task INSTALL_DIR=/path/to/bin` のように指定してください。

## カスタマイズ

このリポジトリをフォークまたは参考に独自の `Taskfile.yml` を作成し、次のように指定して利用できます。

```sh
slnk preset --repo <owner>/<repo> --branch <branch>
```
