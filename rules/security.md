---
description: セキュリティに関する必須チェック
alwaysApply: true
---

# セキュリティルール

## 禁止事項

### シークレットのハードコーディング

以下を**絶対にコードに含めない**：

- API キー
- パスワード
- トークン
- 秘密鍵
- 接続文字列（認証情報を含むもの）

### コミット禁止ファイル

- `.env`
- `.env.local`
- `credentials.json`
- `*.pem`
- `*.key`
- `secrets.yaml`

## 必須チェック

### 入力バリデーション

すべての外部入力を検証：

- ユーザー入力
- API リクエスト
- ファイルアップロード
- URL パラメータ

### SQL インジェクション対策

```python
# 禁止
cursor.execute(f"SELECT * FROM users WHERE id = {user_id}")

# 正しい
cursor.execute("SELECT * FROM users WHERE id = ?", (user_id,))
```

### XSS 対策

```typescript
// 禁止
element.innerHTML = userInput;

// 正しい
element.textContent = userInput;
```

## Worktree 間の分離

### 原則

- 各 worktree は独立した環境
- worktree 間で認証情報を共有しない
- `.env` は worktree ごとに個別設定

### 実行時のみコピー

認証が必要な場合：

1. メイン worktree で `.env` を設定
2. 並列実行時に各 worktree にコピー
3. 実行完了後に削除

## 依存関係の監査

定期的に脆弱性チェック：

```bash
# Node.js
npm audit

# Python
uv run pip-audit

# Go
govulncheck ./...
```

## ログ出力の注意

ログに以下を含めない：

- パスワード
- トークン
- 個人情報（PII）
- セッション ID
