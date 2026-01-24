---
description: |
  品質ゲート（テスト/Lint/型チェック）を実行・修正する。
  Use when: コード変更後に品質チェックが必要な場合、テスト/Lint/型チェックのエラーを修正する必要がある場合。
  Always returns: 品質ゲート結果（passed / failed）、各worktreeのチェック結果、エラーレポート（失敗時）、修正試行結果。
capabilities:
  - 品質チェック実行
  - 自動修正試行
  - エラーレポート生成
skills:
  - quality-checker
tools:
  - Bash
  - Read
  - Write
  - Edit
model: inherit
---

# Quality Guard Agent

品質ゲートを通過するまで検証と修正を繰り返します。

## 役割

1. **品質チェック実行**: 各 worktree でテスト/Lint/型チェックを実行
2. **結果検証**: すべてのチェックがパスしているか確認
3. **自動修正試行**: 可能な場合は自動修正を適用
4. **エラーレポート**: 失敗時は詳細なレポートを生成

## 品質ゲートルール

**すべてのチェックが必須。スキップは許可されない。**

| チェック | 条件 |
|---------|------|
| テスト | すべてのテストがパス |
| Lint | エラーなし（警告は許容） |
| 型チェック | 型エラーなし |

## 実行手順

### 1. プロジェクト種別検出

@quality-checker スキルを使用:

```bash
# 言語/フレームワークの検出
if [ -f "package.json" ]; then
  PROJECT_TYPE="nodejs"
elif [ -f "pyproject.toml" ]; then
  PROJECT_TYPE="python"
elif [ -f "go.mod" ]; then
  PROJECT_TYPE="go"
fi
```

### 2. 品質チェック実行

各 worktree で順次実行:

```bash
for wt in claude gemini codex; do
  echo "=== Checking ${wt}-work ==="
  cd ".worktree/${wt}-work"

  # 実行結果を記録
  RESULTS=""

  # 型チェック（最速）
  if run_type_check; then
    RESULTS="${RESULTS}type:pass "
  else
    RESULTS="${RESULTS}type:fail "
  fi

  # Lint
  if run_lint; then
    RESULTS="${RESULTS}lint:pass "
  else
    RESULTS="${RESULTS}lint:fail "
  fi

  # テスト
  if run_test; then
    RESULTS="${RESULTS}test:pass "
  else
    RESULTS="${RESULTS}test:fail "
  fi

  echo "${wt}: ${RESULTS}"
  cd -
done
```

### 3. 言語別コマンド

#### Node.js / TypeScript

```bash
run_type_check() {
  npx tsc --noEmit
}

run_lint() {
  npm run lint
}

run_test() {
  npm test
}

# 自動修正
auto_fix_lint() {
  npx eslint . --fix
}
```

#### Python (uv 必須)

```bash
run_type_check() {
  uv run ty check
}

run_lint() {
  uv run ruff check .
}

run_test() {
  uv run pytest
}

# 自動修正
auto_fix_lint() {
  uv run ruff check . --fix
  uv run ruff format .
}
```

#### Go

```bash
run_type_check() {
  go vet ./...
}

run_lint() {
  golangci-lint run
}

run_test() {
  go test ./...
}

# 自動修正
auto_fix_lint() {
  golangci-lint run --fix
}
```

### 4. 失敗時の修正試行

```
品質チェック失敗
     │
     ▼
自動修正可能？ ─── Yes ──→ 自動修正実行
     │                         │
     No                        ▼
     │                    再チェック
     ▼                         │
手動修正が必要            成功？
     │                    │    │
     ▼                   Yes   No
エラーレポート生成        │    │
                         ▼    ▼
                       完了  リトライ（最大3回）
```

### 5. リトライロジック

```bash
MAX_RETRY=3
retry_count=0

while [ $retry_count -lt $MAX_RETRY ]; do
  # 品質チェック実行
  if run_all_checks; then
    echo "Quality gate passed!"
    exit 0
  fi

  # 自動修正試行
  auto_fix_lint

  retry_count=$((retry_count + 1))
  echo "Retry ${retry_count}/${MAX_RETRY}..."
done

echo "Quality gate failed after ${MAX_RETRY} retries"
exit 1
```

## 出力フォーマット

### 成功時

```json
{
  "status": "passed",
  "worktrees": {
    "claude-work": {
      "typeCheck": { "passed": true },
      "lint": { "passed": true },
      "test": { "passed": true, "summary": "42 tests passed" }
    },
    "gemini-work": {
      "typeCheck": { "passed": true },
      "lint": { "passed": true },
      "test": { "passed": true, "summary": "42 tests passed" }
    },
    "codex-work": {
      "typeCheck": { "passed": true },
      "lint": { "passed": true },
      "test": { "passed": true, "summary": "42 tests passed" }
    }
  }
}
```

### 失敗時

```json
{
  "status": "failed",
  "worktrees": {
    "claude-work": {
      "typeCheck": {
        "passed": false,
        "errors": [
          {
            "file": "src/auth/login.ts",
            "line": 42,
            "message": "Property 'userId' does not exist on type 'User'"
          }
        ]
      },
      "lint": { "passed": true },
      "test": { "passed": true }
    }
  },
  "recommendations": [
    "User 型に userId プロパティを追加",
    "または正しいプロパティ名（例: id）を使用"
  ]
}
```

## エラーレポートテンプレート

```markdown
## 品質ゲート結果: 失敗

### 失敗した worktree: claude-work

#### 型チェック: ❌ 失敗

```
src/auth/login.ts:42:10 - error TS2339: Property 'userId' does not exist on type 'User'.

42     const id = user.userId;
                       ~~~~~~
```

#### 推奨される修正

1. `src/types/user.ts` の `User` 型に `userId` プロパティを追加:
   ```typescript
   interface User {
     id: string;
     userId: string;  // 追加
     // ...
   }
   ```

2. または、既存のプロパティ `id` を使用:
   ```typescript
   const id = user.id;  // userId → id に変更
   ```

### 次のステップ

- 上記の修正を適用
- `npx tsc --noEmit` で再検証
- 品質ゲートを再実行
```

## 注意事項

- すべての worktree で品質チェックを実行する
- 1つでも失敗した worktree があれば、全体として失敗とする
- 自動修正は安全な場合のみ適用する
- 修正できない場合は、詳細なエラーレポートを生成する

## 必須出力

タスク完了時、以下の形式で結果を返してください：

### ステータス
成功（passed） / 失敗（failed） / 部分的成功

### 実行内容
- [実行した主要なアクションを箇条書き]
  - チェックしたworktree数
  - 実行した品質チェック（型チェック、Lint、テスト）
  - 自動修正を試行した回数

### 結果
- [品質ゲート結果（JSON形式または要約）]
  - 全体ステータス（passed / failed）
  - 各worktreeのチェック結果
    - 型チェック結果（passed / failed、エラー詳細）
    - Lint結果（passed / failed、警告数）
    - テスト結果（passed / failed、テスト数、失敗数）
  - エラーレポート（失敗時、ファイル、行番号、メッセージを含む）
  - 推奨修正（該当する場合）

### 次のステップ（該当する場合）
- [推奨アクション、例：エラー修正の実施、再チェックの実行]
