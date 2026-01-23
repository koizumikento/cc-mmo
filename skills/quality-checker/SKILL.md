---
name: quality-checker
description: テスト/Lint/型チェックを実行する。品質ゲート通過確認時に使用。
---

# Quality Checker

テスト、Lint、型チェックを実行して、コード品質を検証します。

## 品質ゲートルール

**すべてのチェックが必須です。スキップは許可されません。**

| チェック | 条件 |
|---------|------|
| テスト | すべてのテストがパス |
| Lint | エラーなし（警告は許容） |
| 型チェック | 型エラーなし |

## 実行順序

効率的なフィードバックのため、以下の順序で実行：

1. **型チェック** - 最速、多くのエラーを検出
2. **Lint** - 中速
3. **テスト** - 最遅、最も包括的

## 言語別コマンド

### Node.js / TypeScript

```bash
# package.json 存在確認後に実行

# 型チェック
npx tsc --noEmit

# Lint
npm run lint

# テスト
npm test
```

**代替コマンド:**

```bash
# ESLint 直接実行
npx eslint . --ext .ts,.tsx,.js,.jsx

# Jest 直接実行
npx jest

# Vitest 直接実行
npx vitest run
```

### Python (uv 必須)

```bash
# pyproject.toml 存在確認後に実行
# 重要: pip/poetry/conda は使用禁止、必ず uv を使う

# 型チェック
uv run ty check

# Lint
uv run ruff check .

# フォーマット確認
uv run ruff format --check .

# テスト
uv run pytest
```

**自動修正:**

```bash
# Lint 自動修正
uv run ruff check . --fix

# フォーマット適用
uv run ruff format .
```

### Go

```bash
# go.mod 存在確認後に実行

# 型チェック（静的解析）
go vet ./...

# Lint
golangci-lint run

# テスト
go test ./...
```

**詳細オプション:**

```bash
# テスト（カバレッジ付き）
go test -cover ./...

# テスト（詳細出力）
go test -v ./...
```

## 結果フォーマット

```json
{
  "passed": true,
  "results": {
    "typeCheck": {
      "passed": true,
      "command": "npx tsc --noEmit",
      "output": "",
      "exitCode": 0
    },
    "lint": {
      "passed": true,
      "command": "npm run lint",
      "output": "",
      "exitCode": 0
    },
    "tests": {
      "passed": true,
      "command": "npm test",
      "output": "Tests: 42 passed, 42 total",
      "exitCode": 0
    }
  }
}
```

## 失敗時の対応

### 失敗フロー

```
品質チェック実行
     │
     ▼
いずれか失敗？
     │
     ├─ No → 成功レポート返却
     │
     └─ Yes → 修正試行（最大3回）
                  │
                  ├─ 成功 → 成功レポート返却
                  │
                  └─ 3回失敗 → 失敗レポート返却
                               ユーザーに手動介入を要求
```

### 自動修正試行

一部のエラーは自動修正が可能：

| チェック | 自動修正コマンド |
|---------|-----------------|
| ESLint | `npx eslint . --fix` |
| Ruff | `uv run ruff check . --fix` |
| Prettier | `npx prettier --write .` |

### エラー報告テンプレート

```markdown
## 品質チェック失敗

### 失敗したチェック
- 型チェック: ❌

### エラー詳細
```
src/auth/login.ts:42:10 - error TS2339: Property 'userId' does not exist on type 'User'.
```

### 推奨される修正
1. `User` 型に `userId` プロパティを追加
2. または、正しいプロパティ名（例: `id`）を使用
```

## 設定検出

### Node.js

```bash
# テストフレームワーク検出
[ -f "jest.config.js" ] && echo "jest"
[ -f "vitest.config.ts" ] && echo "vitest"
grep -q '"test":' package.json && echo "npm test available"

# Lint 設定検出
[ -f ".eslintrc.js" ] || [ -f ".eslintrc.json" ] && echo "eslint"
[ -f "biome.json" ] && echo "biome"
```

### Python

```bash
# テストフレームワーク検出
grep -q "pytest" pyproject.toml && echo "pytest"

# Lint 設定検出
grep -q "ruff" pyproject.toml && echo "ruff"
grep -q "flake8" pyproject.toml && echo "flake8"

# 型チェッカー検出
grep -q "ty" pyproject.toml && echo "ty"
grep -q "mypy" pyproject.toml && echo "mypy"
```

## 品質ゲート設定

```yaml
quality_gate:
  required: true  # 必須、スキップ不可

  checks:
    test:
      enabled: true
      fail_on_error: true

    lint:
      enabled: true
      fail_on_error: true
      allow_warnings: true

    type:
      enabled: true
      fail_on_error: true

  on_failure:
    max_retry: 3
    action: fix_and_retry

  on_all_retry_failed:
    action: report_to_user
```
