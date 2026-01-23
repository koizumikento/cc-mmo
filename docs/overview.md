# MMO 概要

## 目的

- Claude Code を司令塔として、タスクに応じて Codex CLI / Gemini CLI に並列で処理を委譲
- 複数モデルの視点を得ることで、実装品質とレビュー精度を向上
- クリーンアーキテクチャに基づく設計原則の徹底

## 設計方針

- **公式 CLI のみ対応**: Claude Code / Codex CLI / Gemini CLI の公式ツールのみを対象。Aider, Continue 等のサードパーティ CLI は対応しない
- **チーム共有**: 本プラグインをリポジトリに配置することで、チーム全体で設定・ワークフローを共有

## 前提条件

### 共通要件

- Git
- uv（Python プロジェクト用パッケージマネージャ）
- ChatGPT Plus/Pro サブスクリプション（Codex CLI 用）
- Google アカウント（Gemini CLI 用）

> **Python ルール**: Python プロジェクトでは **uv を必須**とする。pip/pip-tools/poetry/conda 等は使用禁止。

### 認証設定

```bash
# Claude Code 認証
claude login

# Codex CLI 認証（ブラウザでOAuth）
codex login

# Gemini CLI 認証（ブラウザでOAuth）
gemini
```

## 設計判断サマリ

| 項目 | 決定 | 理由 |
|------|------|------|
| 振り分け方式 | ハイブリッド（自動+手動） | 柔軟性と利便性の両立 |
| 結果統合 | Claude が解釈・要約 | 一貫性のある出力 |
| コンテキスト | 3層モデル、基本インライン | 確実性重視 |
| 会話履歴 | 基本独立、明示時のみ引き継ぎ | コンテキスト汚染防止 |
| タイムアウト | 進捗ベース、無応答60s | タスク継続優先 |
| リトライ | 最大3回 | 適度な粘り強さ |
| フォールバック | Claude | 最終的な信頼性確保 |
| 新規プロジェクト | クリーンアーキテクチャ | 保守性・テスタビリティ |
| ドキュメント | PlantUML (docs/) | 可視化・バージョン管理 |
| 品質ゲート | 必須 (test/lint/type) | 品質担保 |
| Python 環境 | uv 必須 | 依存関係の一貫性・高速性 |
| Python ツール | ruff + ty + pytest | モダンで高速なツールチェーン |
