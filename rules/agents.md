---
description: エージェントの使い分けと委譲ルール
alwaysApply: false
---

# エージェント使用ルール

## エージェント一覧

| エージェント | 役割 | 呼び出し元 |
|-------------|------|-----------|
| Analyzer | プロジェクト解析・タスク分解 | コマンド |
| Parallel Executor | 並列実行管理 | Analyzer |
| Quality Guard | 品質検証 | Parallel Executor |
| Integrator | 結果統合 | Quality Guard |

## 委譲先の選択基準

### Analyzer Agent

以下の場合に使用：

- プロジェクト構造の把握が必要
- タスクを小さな単位に分解する必要がある
- 依存関係の特定が必要

### Parallel Executor Agent

以下の場合に使用：

- 複数の CLI で並列実行する
- worktree の作成・管理が必要
- 各 CLI へのプロンプト配信

### Quality Guard Agent

以下の場合に使用：

- 変更後の品質チェック
- テスト・Lint・型チェックの実行
- 失敗時の自動修正

### Integrator Agent

以下の場合に使用：

- 複数の実装結果の比較
- マージ案の作成
- ユーザーへの提案

## 単独実行 vs 並列実行

| 条件 | 実行方式 | コマンド |
|------|----------|---------|
| 単純なタスク | 単独（Claude） | `/mmo:solo claude` |
| 複数の視点が欲しい | 並列 | `/mmo:implement` |
| レビュー | 並列 | `/mmo:review` |
| 設計・分析 | 単独（Claude） | `/mmo:design`, `/mmo:analyze` |

## エージェント間の通信

### コンテキスト共有

- 各エージェントは前のエージェントの出力を受け取る
- 共有情報：タスク内容、ファイルパス、エラー情報

### エスカレーション

- 自動修正で解決できない場合 → ユーザーに報告
- 3回リトライしても失敗 → 次のエージェントに進まない
