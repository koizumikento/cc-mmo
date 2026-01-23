# 品質ゲート

## 定義

```yaml
quality_gate:
  required: true  # 必須、スキップ不可

  checks:
    test:
      commands:
        - npm test                    # Node.js
        - uv run pytest               # Python (uv必須)
        - go test ./...               # Go
      detect_from: [package.json, pyproject.toml, go.mod]

    lint:
      commands:
        - npm run lint                # Node.js
        - uv run ruff check .         # Python (uv必須)
        - golangci-lint run           # Go
      detect_from: [.eslintrc*, pyproject.toml, .golangci.yml]

    type:
      commands:
        - npx tsc --noEmit            # TypeScript
        - uv run ty check             # Python (uv必須)
        - go vet ./...                # Go
      detect_from: [tsconfig.json, pyproject.toml, go.mod]

  on_failure:
    max_retry: 3
    action: fix_and_retry  # 自動修正を試みる

  on_all_retry_failed:
    action: report_to_user  # 手動介入を求める
```

## Python プロジェクトルール

**必須**: Python プロジェクトでは以下のルールを厳守する。

| 項目 | ツール | 備考 |
|------|--------|------|
| パッケージ管理 | uv | pip/poetry/conda 禁止 |
| Linter | ruff | `uv run ruff check .` |
| Formatter | ruff | `uv run ruff format .` |
| 型チェック | ty | `uv run ty check` |

> **ty**: Astral（ruff 開発元）製の Python 型チェッカー。高速で ruff との親和性が高い。
| テスト | pytest | `uv run pytest` |

```bash
# 新規Pythonプロジェクトの初期化
uv init
uv add --dev ruff ty pytest

# pyproject.toml に追加される
# [tool.ruff]
# [tool.ty]
# [tool.pytest.ini_options]
```

## 言語別コマンド一覧

| 言語 | テスト | Lint | 型チェック |
|------|--------|------|-----------|
| TypeScript | `npm test` | `npm run lint` | `npx tsc --noEmit` |
| Python | `uv run pytest` | `uv run ruff check .` | `uv run ty check` |
| Go | `go test ./...` | `golangci-lint run` | `go vet ./...` |
| Flutter | `fvm flutter test` | `fvm dart analyze` | - |

## Flutter プロジェクトルール

**必須**: Flutter プロジェクトでは FVM 経由でコマンドを実行する。

| 項目 | ツール | 備考 |
|------|--------|------|
| Flutter バージョン管理 | FVM | 直接 flutter コマンド禁止 |
| 静的解析 | dart analyze | `fvm dart analyze` |
| フォーマッター | dart format | `fvm dart format .` |
| テスト | flutter test | `fvm flutter test` |

```bash
# FVM セットアップ
fvm use <version>

# 品質チェック
fvm dart analyze
fvm flutter test
```

## 実行タイミング

- 各 worktree での実装完了後
- マージ前の最終確認
- hooks による自動実行
