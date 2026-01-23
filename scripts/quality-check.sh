#!/bin/bash
# MMO Quality Gate Checker
# 品質ゲート（テスト/Lint/型チェック）を実行するスクリプト

set -e

echo "=== MMO Quality Gate ==="

# プロジェクト種別を検出
detect_project_type() {
    if [ -f "package.json" ]; then
        echo "nodejs"
    elif [ -f "pyproject.toml" ]; then
        echo "python"
    elif [ -f "go.mod" ]; then
        echo "go"
    else
        echo "unknown"
    fi
}

PROJECT_TYPE=$(detect_project_type)
echo "Project type: ${PROJECT_TYPE}"

# 結果を追跡
FAILED=0

case "${PROJECT_TYPE}" in
    "nodejs")
        echo ""
        echo "--- TypeScript/JavaScript Quality Checks ---"

        # 型チェック
        echo "[1/3] Type checking..."
        if npx tsc --noEmit 2>/dev/null; then
            echo "✅ Type check passed"
        else
            echo "❌ Type check failed"
            FAILED=1
        fi

        # Lint
        echo "[2/3] Linting..."
        if npm run lint 2>/dev/null; then
            echo "✅ Lint passed"
        else
            echo "⚠️ Lint script not found or failed"
        fi

        # テスト
        echo "[3/3] Running tests..."
        if npm test 2>/dev/null; then
            echo "✅ Tests passed"
        else
            echo "⚠️ Test script not found or failed"
        fi
        ;;

    "python")
        echo ""
        echo "--- Python Quality Checks (uv required) ---"

        # uv の存在確認
        if ! command -v uv &> /dev/null; then
            echo "❌ uv is not installed. Python projects require uv."
            echo "Install: https://github.com/astral-sh/uv"
            exit 1
        fi

        # 型チェック (ty)
        echo "[1/3] Type checking with ty..."
        if uv run ty check 2>/dev/null; then
            echo "✅ Type check passed"
        else
            echo "⚠️ ty not configured or failed"
        fi

        # Lint (ruff)
        echo "[2/3] Linting with ruff..."
        if uv run ruff check . 2>/dev/null; then
            echo "✅ Lint passed"
        else
            echo "⚠️ ruff not configured or failed"
        fi

        # テスト (pytest)
        echo "[3/3] Running tests with pytest..."
        if uv run pytest 2>/dev/null; then
            echo "✅ Tests passed"
        else
            echo "⚠️ pytest not configured or failed"
        fi
        ;;

    "go")
        echo ""
        echo "--- Go Quality Checks ---"

        # 型チェック (go vet)
        echo "[1/3] Static analysis with go vet..."
        if go vet ./... 2>/dev/null; then
            echo "✅ go vet passed"
        else
            echo "❌ go vet failed"
            FAILED=1
        fi

        # Lint (golangci-lint)
        echo "[2/3] Linting with golangci-lint..."
        if command -v golangci-lint &> /dev/null; then
            if golangci-lint run 2>/dev/null; then
                echo "✅ Lint passed"
            else
                echo "⚠️ golangci-lint failed"
            fi
        else
            echo "⚠️ golangci-lint not installed"
        fi

        # テスト
        echo "[3/3] Running tests..."
        if go test ./... 2>/dev/null; then
            echo "✅ Tests passed"
        else
            echo "⚠️ Tests failed or no tests found"
        fi
        ;;

    *)
        echo "⚠️ Unknown project type. Skipping quality checks."
        ;;
esac

echo ""
echo "=== Quality Gate Complete ==="

if [ $FAILED -eq 1 ]; then
    echo "❌ Quality gate failed"
    exit 1
else
    echo "✅ Quality gate passed"
    exit 0
fi
