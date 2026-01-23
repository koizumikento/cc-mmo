# CLAUDE.md - MMO プラグイン使用プロジェクト

このプロジェクトは cc-mmo プラグインを使用しています。

## プロジェクト概要

<!-- プロジェクトの説明を記載 -->

- **言語**: TypeScript / Python / Go
- **フレームワーク**:
- **データベース**:

## コマンド

```bash
# 並列実装（Claude + Gemini + Codex）
/mmo:implement <機能説明>

# コードレビュー（Gemini + Codex）
/mmo:review [対象ファイルまたはPR番号]

# リファクタリング（Claude + Gemini + Codex）
/mmo:refactor <対象と方針>

# プロジェクト分析（Claude のみ）
/mmo:analyze

# 設計・PlantUML 生成（Claude のみ）
/mmo:design <説明>

# 単一 CLI 実行
/mmo:solo <claude|gemini|codex> <タスク>
```

## 品質ゲート

すべての変更は以下を通過する必要があります（スキップ不可）：

| チェック | コマンド |
|----------|---------|
| テスト | `npm test` / `uv run pytest` / `go test ./...` |
| Lint | `npm run lint` / `uv run ruff check .` / `golangci-lint run` |
| 型チェック | `npx tsc --noEmit` / `uv run ty check` / `go vet ./...` |

## Python ルール

- **パッケージマネージャ**: uv のみ使用可
- **禁止**: pip, poetry, conda

```bash
# 依存関係追加
uv add <package>
uv add --dev <package>

# 実行
uv run <script>
```

## ディレクトリ構造

```
src/
├── domain/           # エンティティ、値オブジェクト
├── application/      # ユースケース、サービス
├── infrastructure/   # 外部依存（DB、API）
├── presentation/     # UI、API endpoints
└── shared/           # 横断的関心事
```

## 開発フロー

1. `/mmo:analyze` でプロジェクト分析
2. `/mmo:design` で設計・アーキテクチャ図作成
3. `/mmo:implement` で並列実装
4. `/mmo:review` でコードレビュー
5. 品質ゲート通過後、マージ
