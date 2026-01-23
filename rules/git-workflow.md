---
description: git worktree と並列実行のルール
alwaysApply: true
---

# Git ワークフロー

## Worktree ルール

### 作成場所

- `.worktree/` ディレクトリ内のみに作成
- プロジェクトルートに直接作成しない

### 命名規則

```
.worktree/<cli>-work-<timestamp>
```

例：
- `.worktree/claude-work-20250123-143022`
- `.worktree/gemini-work-20250123-143022`
- `.worktree/codex-work-20250123-143022`

### ライフサイクル

1. タスク開始時に作成
2. 品質ゲート通過後、Integrator で統合
3. 統合完了後、必ずクリーンアップ

### クリーンアップ

```bash
git worktree remove .worktree/<name>
git branch -d worktree/<name>
```

## ブランチ運用

### 禁止事項

- `main` / `master` への直接コミット
- `--force` push（特に main/master へ）
- `--no-verify` オプション

### 推奨フロー

1. feature ブランチを作成
2. worktree で並列実装
3. 統合結果を feature ブランチにコミット
4. PR を作成してレビュー
5. main にマージ

## コミットメッセージ

### 形式

```
<type>(<scope>): <subject>

<body>

Co-Authored-By: <cli-name>
```

### タイプ

- `feat`: 新機能
- `fix`: バグ修正
- `refactor`: リファクタリング
- `docs`: ドキュメント
- `test`: テスト
- `chore`: その他

### 並列実行の場合

統合結果のコミットには、採用した CLI を明記：

```
feat(auth): 2要素認証を追加

- TOTP ベースの認証を実装
- バックアップコードを生成

Integrated from: Claude, Gemini
Primary: Claude
Co-Authored-By: Claude <noreply@anthropic.com>
```
