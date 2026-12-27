<img src="docs/images/icon.png" width="96" alt="">

# AI Agent Config

**Cursor・Claude Code・GitHub Copilot で共通のルールと、手元の環境を整えるスクリプト。**

![platform: macOS | Linux | Windows](https://img.shields.io/badge/platform-macOS%20%7C%20Linux%20%7C%20Windows-222226?style=flat-square)
![language: Shell](https://img.shields.io/badge/language-Shell-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![license: MIT](https://img.shields.io/badge/license-MIT-555555?style=flat-square)

![rules/ の原本から、Cursor・Claude Code・GitHub Copilot 用のルールと AGENTS.md を作る流れ](docs/images/screen.png)

## 機能

- `rules/` の原本から、ツールごとのルールと `AGENTS.md` を作る
- 手元の MCP の設定（`.cursor/mcp.json`）を作る
- 隣にあるリポジトリをまとめた Cursor のワークスペースを作る
- 全リポジトリで使う版・タグ・リリースの決まりと `scripts/version.sh` の原本を持つ

## 動作要件

| 使う機能 | 要るもの | 無いとき |
|---|---|---|
| 基本の準備 | Git | 止まる |
| ワークスペースと draw.io MCP | Node.js 20 以降 | draw.io を設定から外す |
| MarkItDown MCP | Python 3.10 以降 | 警告を出して飛ばす |
| GitHub MCP | `GITHUB_MCP_PAT` | トークンを渡すまで外す |
| Context7 の上限を上げる | `CONTEXT7_API_KEY` | 匿名で使う |

## インストール

1. 作業するリポジトリの隣に clone する。

   ```bash
   git clone https://github.com/iam74k4/Tool-AgentConfig.git
   cd Tool-AgentConfig
   ```

2. 準備のスクリプトを動かす。

   ```bash
   ./scripts/setup.sh
   ```

   ```powershell
   .\scripts\setup.ps1
   ```

3. できた `<リポジトリ>.code-workspace` を Cursor で開き、Cursor を完全に終了して開き直す（`.cursor/mcp.json` を読み込ませるため）。

隣のリポジトリが増減したら、もう一度動かす。

## 使い方

ルールは `rules/` を直してから、写しを作り直す。`.cursor/rules/generated/`・`.claude/rules/`・`.github/instructions/` は手で直さない。

```bash
node scripts/sync-rules.mjs            # 写しを作り直す
node scripts/sync-rules.mjs --check    # 写しがずれていたら失敗する
./scripts/doctor.sh                    # 環境を調べる（何も変えない）
```

オプションと全コマンドは [docs/setup.md](docs/setup.md)。

## ドキュメント

| 文書 | 中身 |
|---|---|
| [docs/setup.md](docs/setup.md) | 必要なもの、コマンド、ルールの仕組み、ワークスペース |
| [docs/release-policy.md](docs/release-policy.md) | 全リポジトリ共通の、版・タグ・リリースの決まり |
| [rules/docs/readme.md](rules/docs/readme.md) | 全リポジトリ共通の、README の型 |
| [.cursor/README.md](.cursor/README.md) | Cursor 用の設定の目次 |
| [.cursor/docs/mcp.md](.cursor/docs/mcp.md) | MCP の設定と安全 |
| [.cursor/scripts/README.md](.cursor/scripts/README.md) | MCP を動かすスクリプト |

## ライセンス

[MIT](LICENSE)
