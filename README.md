# MMO (Multi-Model Orchestrator)

Claude Code プラグインとして、Claude/Codex/Gemini を統合的に活用するオーケストレーションシステム。

## 概要

MMO は複数の AI CLI（Claude, Codex, Gemini）を git worktree で分離された環境で並列実行し、それぞれの視点から得られた実装を比較・統合することで、実装品質とレビュー精度を向上させます。

```
┌─────────────────────────────────────────────────────────────┐
│                    Claude Code (司令塔)                      │
│                                                              │
│   ┌───────────┐      ┌───────────┐      ┌───────────┐      │
│   │  Claude   │      │  Gemini   │      │  Codex    │      │
│   │  worktree │      │  worktree │      │  worktree │      │
│   └─────┬─────┘      └─────┬─────┘      └─────┬─────┘      │
│         │                  │                  │            │
│         └──────────────────┼──────────────────┘            │
│                            ▼                                │
│                    Integrator Agent                         │
│                  (比較・マージ・提案)                        │
└─────────────────────────────────────────────────────────────┘
```

## 前提条件

### 必須

- Git
- Claude Code CLI

### オプション（並列実行に必要）

- Codex CLI（ChatGPT Plus/Pro サブスクリプション）
- Gemini CLI（Google アカウント）

### Python プロジェクトの場合

- **uv** が必須（pip/poetry/conda は使用禁止）

## インストール

### 方法 1: マーケットプレイスから（推奨）

```bash
# マーケットプレイスを追加
/plugin marketplace add koizumikento/cc-mmo

# プラグインをインストール
/plugin install cc-mmo@koizumikento-cc-mmo
```

### 方法 2: ローカルパスから

```bash
# リポジトリをクローン
git clone https://github.com/koizumikento/cc-mmo.git

# マーケットプレイスとしてローカルパスを追加
/plugin marketplace add ./cc-mmo

# プラグインをインストール
/plugin install cc-mmo@cc-mmo
```

### 方法 3: 開発・テスト用

```bash
# --plugin-dir フラグで直接読み込み
claude --plugin-dir /path/to/cc-mmo
```

### プラグイン管理

```bash
# インストール済みプラグインを確認
/plugin

# プラグインを無効化
/plugin disable cc-mmo@koizumikento-cc-mmo

# プラグインを再有効化
/plugin enable cc-mmo@koizumikento-cc-mmo

# プラグインをアンインストール
/plugin uninstall cc-mmo@koizumikento-cc-mmo
```

## コマンド

| コマンド | 説明 | 並列対象 |
|---------|------|----------|
| `/mmo:implement <説明>` | 機能実装 | Claude + Gemini + Codex |
| `/mmo:review [対象]` | コードレビュー | Gemini + Codex |
| `/mmo:refactor <対象と方針>` | リファクタリング | Claude + Gemini + Codex |
| `/mmo:analyze [ディレクトリ]` | プロジェクト分析 | Claude のみ |
| `/mmo:design <説明>` | 設計・PlantUML 生成 | Claude のみ |
| `/mmo:solo <cli> <タスク>` | 単一 CLI で実行 | 指定した CLI |

### 使用例

```bash
# 並列実装
/mmo:implement ユーザー認証に2要素認証を追加

# コードレビュー
/mmo:review src/auth/login.ts
/mmo:review #123  # PR番号

# リファクタリング
/mmo:refactor src/services/ を Clean Architecture に移行

# プロジェクト分析
/mmo:analyze

# 設計・ドキュメント生成
/mmo:design 注文管理システム

# 単一 CLI 実行
/mmo:solo claude バリデーション関数を追加
```

## アーキテクチャ

### ディレクトリ構造

```
cc-mmo/
├── .claude-plugin/
│   ├── marketplace.json       # マーケットプレイス公開情報
│   └── plugin.json            # プラグインマニフェスト
├── agents/                    # エージェント定義
│   ├── analyzer.md            # プロジェクト解析・タスク分解
│   ├── parallel-executor.md   # 並列実行
│   ├── quality-guard.md       # 品質検証
│   └── integrator.md          # 結果統合
├── commands/                  # スラッシュコマンド
│   ├── implement.md
│   ├── review.md
│   ├── refactor.md
│   ├── analyze.md
│   ├── design.md
│   └── solo.md
├── contexts/                  # コマンド実行時のコンテキスト
│   ├── implement.md
│   ├── review.md
│   └── design.md
├── rules/                     # 品質ルール・コーディング規約
│   ├── python.md              # Python プロジェクトルール
│   ├── flutter.md             # Flutter プロジェクトルール
│   ├── quality-gate.md        # 品質ゲートルール
│   ├── git-workflow.md        # Git ワークフロー
│   ├── parallel-execution.md  # 並列実行ルール
│   ├── security.md            # セキュリティルール
│   ├── agents.md              # エージェント動作ルール
│   ├── coding-style.md        # コーディングスタイル
│   └── testing.md             # テストルール
├── skills/                    # スキル定義
│   ├── worktree-manager/      # git worktree 管理
│   ├── cli-executor/          # CLI 実行
│   ├── project-detector/      # プロジェクト種別検出
│   ├── quality-checker/       # 品質チェック
│   ├── codebase-reader/       # コードベース解析
│   ├── diff-analyzer/         # 差分分析
│   ├── doc-generator/         # ドキュメント生成
│   └── clean-arch-scaffold/   # クリーンアーキテクチャ雛形
├── hooks/
│   └── hooks.json             # イベントフック
├── examples/                  # サンプルファイル
│   ├── CLAUDE.md              # チーム用 CLAUDE.md サンプル
│   └── user-CLAUDE.md         # 個人用 CLAUDE.md サンプル
├── scripts/
│   ├── quality-check.sh       # 品質チェックスクリプト
│   ├── post-worktree-setup.sh # worktree セットアップ後処理
│   └── cleanup-worktrees.sh   # worktree クリーンアップ
└── docs/                      # ドキュメント
```

### 実行フロー

```
タスク受付
    │
    ▼
┌─────────────────────────────────────┐
│ 1. Analyzer Agent                   │
│    - プロジェクト判定（新規/既存）   │
│    - タスク分解・依存関係特定        │
└─────────────────────────────────────┘
    │
    ▼
┌─────────────────────────────────────┐
│ 2. Parallel Executor Agent          │
│    - git worktree 作成              │
│    - Claude/Gemini/Codex 並列実行   │
└─────────────────────────────────────┘
    │
    ▼
┌─────────────────────────────────────┐
│ 3. Quality Guard Agent              │
│    - テスト / Lint / 型チェック     │
│    - 失敗時: 自動修正 → リトライ    │
└─────────────────────────────────────┘
    │
    ▼
┌─────────────────────────────────────┐
│ 4. Integrator Agent                 │
│    - 3つの実装を比較                │
│    - マージ案作成・ユーザー承認     │
│    - worktree クリーンアップ        │
└─────────────────────────────────────┘
```

## 品質ゲート

すべての変更は品質ゲートを通過する必要があります（スキップ不可）。

| 言語 | テスト | Lint | 型チェック |
|------|--------|------|-----------|
| TypeScript | `npm test` | `npm run lint` | `npx tsc --noEmit` |
| Python | `uv run pytest` | `uv run ruff check .` | `uv run ty check` |
| Go | `go test ./...` | `golangci-lint run` | `go vet ./...` |
| Flutter | `fvm flutter test` | `fvm dart analyze` | - |

## 統合モード

並列実行後の統合方法：

| モード | 説明 |
|--------|------|
| auto-merge | 競合がなければ自動マージ |
| propose | 3つの差分を提示、ユーザーが選択 |
| hybrid | ファイルごとに最適な実装を選択 |
| vote | 相互レビューで多数決 |

## 設計原則

### 新規プロジェクト

クリーンアーキテクチャに基づくスキャフォールディングを提案：

```
src/
├── domain/           # エンティティ、値オブジェクト
├── application/      # ユースケース、サービス
├── infrastructure/   # 外部依存（DB、API）
├── presentation/     # UI、API endpoints
└── shared/           # 横断的関心事
```

### 既存プロジェクト

実態把握の優先順位：

1. ドキュメント層（README, docs/, CLAUDE.md）
2. テストコード層（仕様として読む）
3. 型定義層（ドメインモデル理解）
4. 構造層（ディレクトリ、設定）
5. 実装コード（上記で理解してから）

## CLI 認証設定

```bash
# Claude Code
claude login

# Codex CLI
codex login

# Gemini CLI
gemini  # 初回起動時に認証フロー
```

## ドキュメント

詳細な設計情報は [docs/](./docs/) を参照してください。

| ドキュメント | 内容 |
|-------------|------|
| [overview.md](./docs/overview.md) | 概要・目的・設計判断サマリ |
| [architecture.md](./docs/architecture.md) | アーキテクチャ・タスクフロー・統合モード |
| [design-principles.md](./docs/design-principles.md) | クリーンアーキテクチャ・実態把握の優先順位 |
| [quality-gate.md](./docs/quality-gate.md) | 品質ゲート・Python ルール |
| [error-handling.md](./docs/error-handling.md) | エラーハンドリング・コンテキスト共有 |

## ライセンス

MIT

## 関連リンク

- [Claude Code Plugins ドキュメント](https://code.claude.com/docs/ja/plugins)
- [Codex CLI](https://github.com/openai/codex)
- [Gemini CLI](https://github.com/google/gemini-cli)
