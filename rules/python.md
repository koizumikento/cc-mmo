---
description: Python プロジェクトの必須ルール
globs: ["**/*.py", "**/pyproject.toml", "**/requirements*.txt"]
alwaysApply: false
---

# Python 環境ルール

## パッケージマネージャ

**uv のみ使用可能**

### 禁止ツール

- pip / pip-tools
- poetry
- conda / mamba
- pipenv

### 依存関係の追加

```bash
# 正しい方法
uv add <package>
uv add --dev <package>

# 禁止（これらは使用しない）
pip install <package>
poetry add <package>
conda install <package>
```

## コマンド一覧

| 操作 | コマンド |
|------|----------|
| 依存関係追加 | `uv add <package>` |
| 開発依存追加 | `uv add --dev <package>` |
| 依存関係インストール | `uv sync` |
| スクリプト実行 | `uv run <script>` |
| テスト | `uv run pytest` |
| Lint | `uv run ruff check .` |
| フォーマット | `uv run ruff format .` |
| 型チェック | `uv run ty check` |

## 仮想環境

- `.venv/` は git 追跡外（.gitignore に含める）
- worktree ではシンボリックリンクで `.venv/` を共有

## pyproject.toml

uv は `pyproject.toml` で依存関係を管理する。`requirements.txt` は使用しない。
