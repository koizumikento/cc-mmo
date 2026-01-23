---
name: project-detector
description: プロジェクトの種別（言語、フレームワーク、ツール）を検出する。品質チェックコマンドの決定時に使用。
---

# Project Detector

プロジェクトの言語、フレームワーク、ビルド/テスト設定を自動検出します。

## 検出対象

1. **言語/ランタイム**: TypeScript, JavaScript, Python, Go, Rust など
2. **パッケージマネージャ**: npm, yarn, pnpm, uv, cargo, go mod
3. **フレームワーク**: React, Next.js, FastAPI, Django など
4. **テストフレームワーク**: Jest, Pytest, Go test など
5. **リンター**: ESLint, Ruff, golangci-lint など

## 検出マーカー

### JavaScript / TypeScript

| ファイル | 検出内容 |
|----------|----------|
| `package.json` | Node.js プロジェクト |
| `tsconfig.json` | TypeScript 使用 |
| `jest.config.*` | Jest テストフレームワーク |
| `.eslintrc*` | ESLint 使用 |

**package.json からの検出:**

```bash
# テストコマンド
jq -r '.scripts.test // empty' package.json

# Lint コマンド
jq -r '.scripts.lint // empty' package.json

# 型チェックコマンド
jq -r '.scripts["type-check"] // .scripts.typecheck // empty' package.json
```

### Python

| ファイル | 検出内容 |
|----------|----------|
| `pyproject.toml` | モダン Python プロジェクト |
| `setup.py` | レガシー Python プロジェクト |
| `requirements.txt` | 依存関係リスト |

**重要: Python プロジェクトでは uv のみ許可**

```
pip, poetry, conda は使用禁止
必ず uv を使用すること
```

**pyproject.toml からの検出:**

```bash
# pytest 存在確認
grep -q "pytest" pyproject.toml && echo "pytest"

# ruff 存在確認
grep -q "ruff" pyproject.toml && echo "ruff"

# ty (旧 mypy) 存在確認
grep -q "ty" pyproject.toml && echo "ty"
```

### Go

| ファイル | 検出内容 |
|----------|----------|
| `go.mod` | Go モジュール |
| `*_test.go` | Go テストファイル |
| `.golangci.yml` | golangci-lint 設定 |

## 検出結果フォーマット

検出した情報を以下の形式で出力：

```json
{
  "language": "typescript",
  "packageManager": "npm",
  "framework": "nextjs",
  "testCommand": "npm test",
  "lintCommand": "npm run lint",
  "typeCheckCommand": "npx tsc --noEmit",
  "buildCommand": "npm run build"
}
```

## 言語別コマンドマッピング

### Node.js / TypeScript

| チェック種別 | コマンド |
|-------------|---------|
| テスト | `npm test` |
| Lint | `npm run lint` |
| 型チェック | `npx tsc --noEmit` |
| ビルド | `npm run build` |

### Python (uv 必須)

| チェック種別 | コマンド |
|-------------|---------|
| テスト | `uv run pytest` |
| Lint | `uv run ruff check .` |
| フォーマット確認 | `uv run ruff format --check .` |
| 型チェック | `uv run ty check` |

### Go

| チェック種別 | コマンド |
|-------------|---------|
| テスト | `go test ./...` |
| Lint | `golangci-lint run` |
| 型チェック | `go vet ./...` |
| ビルド | `go build ./...` |

## 検出フロー

1. **ファイル存在確認**
   ```bash
   ls package.json pyproject.toml go.mod Cargo.toml 2>/dev/null
   ```

2. **言語特定**
   - 最初に見つかったマーカーファイルで判定

3. **詳細設定読み取り**
   - 設定ファイルからスクリプト/ツール情報を抽出

4. **結果出力**
   - JSON 形式で品質チェックコマンドを返却

## 新規プロジェクト判定

以下の条件で新規プロジェクトと判定：

- `package.json` が存在しない（Node.js）
- `pyproject.toml` が存在しない（Python）
- `go.mod` が存在しない（Go）
- `src/` ディレクトリが存在しない
- ソースコードファイルが極めて少ない

新規プロジェクトの場合は、クリーンアーキテクチャに基づくスキャフォールディングを提案。
