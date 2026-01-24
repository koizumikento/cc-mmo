---
description: プロジェクトに AGENTS.md テンプレートを生成
---

# /mmo:init - 初期化

プロジェクトに cc-mmo 用の AGENTS.md テンプレートを生成します。

## 使用方法

```
/mmo:init
```

## 実行フロー

```
1. 既存の AGENTS.md の有無を確認
2. 存在する場合は上書き確認
3. テンプレートを生成
4. プロジェクト固有情報の記入をガイド
```

## 実行詳細

1. プロジェクト種別を検出（例: `package.json` / `pyproject.toml` / `go.mod`）
2. 検出結果に基づき、内部テンプレートのプレースホルダーを自動補完
3. リポジトリルートに `AGENTS.md` が存在する場合は上書き確認
4. `AGENTS.md` を生成（補完済みテンプレートを書き込み）
5. 生成後、未補完項目があれば記入を促す

## 出力例

```
AGENTS.md を生成しました。
以下は自動補完済みです:
- Language
- Setup commands

未補完の項目があれば記入してください:
- Project
- Framework
- Database
```

## 生成される AGENTS.md の内容

内部テンプレートをベースに、プロジェクト検出結果を反映して生成します。

### セクション一覧

| セクション | 内容 | 自動補完 |
|-----------|------|---------|
| Project overview | プロジェクト名、言語、フレームワーク | 部分的 |
| Setup commands | インストール、開発サーバー、テスト | ✅ |
| Workflow | cc-mmo の使用宣言とコマンド選択ガイド | ✅ |
| Quality gate | テスト/Lint/型チェックコマンド | ✅ |
| Python rules | uv 必須ルール（Python のみ） | ✅ |
| Directory structure | クリーンアーキテクチャ構造 | - |

### Workflow セクション（重要）

このセクションにより、Claude は適切なタイミングで cc-mmo コマンドを自動選択します。

```markdown
## Workflow

このプロジェクトでは cc-mmo プラグインを使用します。
タスクに応じて適切なコマンドを自動選択してください:

| タスク種別 | コマンド |
|-----------|---------|
| 機能実装・新機能追加 | /mmo:implement |
| コードレビュー | /mmo:review |
| リファクタリング | /mmo:refactor |
| プロジェクト分析 | /mmo:analyze |
| 設計・図作成 | /mmo:design |
| 単一 CLI 実行 | /mmo:solo |
```

## 注意事項

- 既存の AGENTS.md を誤って上書きしないよう確認プロセスを含める
- 生成後、ユーザーがプロジェクト固有情報を記入すること
