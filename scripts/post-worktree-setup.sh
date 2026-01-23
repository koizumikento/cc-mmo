#!/bin/bash
# MMO Post-Worktree Setup
# worktree 作成後に必要な設定ファイルをコピーするスクリプト

set -e

WORKTREE_PATH="$1"
SOURCE_PATH="${2:-$(pwd)}"

if [ -z "$WORKTREE_PATH" ]; then
    echo "Usage: $0 <worktree_path> [source_path]"
    echo "Example: $0 .worktree/claude-work"
    exit 1
fi

if [ ! -d "$WORKTREE_PATH" ]; then
    echo "Error: Worktree path does not exist: $WORKTREE_PATH"
    exit 1
fi

echo "=== MMO Worktree Setup ==="
echo "Source: ${SOURCE_PATH}"
echo "Target: ${WORKTREE_PATH}"

# 環境変数ファイルのコピー
echo ""
echo "--- Copying environment files ---"
for env_file in .env .env.local .env.development .env.test; do
    if [ -f "${SOURCE_PATH}/${env_file}" ]; then
        cp "${SOURCE_PATH}/${env_file}" "${WORKTREE_PATH}/${env_file}"
        echo "✅ Copied ${env_file}"
    fi
done

# Node.js プロジェクトの場合
if [ -f "${SOURCE_PATH}/package.json" ]; then
    echo ""
    echo "--- Setting up Node.js environment ---"

    # node_modules をシンボリックリンク（高速化）
    if [ -d "${SOURCE_PATH}/node_modules" ]; then
        if [ ! -e "${WORKTREE_PATH}/node_modules" ]; then
            ln -s "$(cd "${SOURCE_PATH}" && pwd)/node_modules" "${WORKTREE_PATH}/node_modules"
            echo "✅ Symlinked node_modules"
        else
            echo "⚠️ node_modules already exists, skipping"
        fi
    else
        echo "⚠️ No node_modules found. Run 'npm install' in worktree."
    fi

    # .next キャッシュをシンボリックリンク（Next.js の場合）
    if [ -d "${SOURCE_PATH}/.next" ]; then
        if [ ! -e "${WORKTREE_PATH}/.next" ]; then
            ln -s "$(cd "${SOURCE_PATH}" && pwd)/.next" "${WORKTREE_PATH}/.next"
            echo "✅ Symlinked .next cache"
        fi
    fi
fi

# Python プロジェクトの場合
if [ -f "${SOURCE_PATH}/pyproject.toml" ]; then
    echo ""
    echo "--- Setting up Python environment (uv) ---"

    # .venv をシンボリックリンク
    if [ -d "${SOURCE_PATH}/.venv" ]; then
        if [ ! -e "${WORKTREE_PATH}/.venv" ]; then
            ln -s "$(cd "${SOURCE_PATH}" && pwd)/.venv" "${WORKTREE_PATH}/.venv"
            echo "✅ Symlinked .venv"
        else
            echo "⚠️ .venv already exists, skipping"
        fi
    else
        echo "⚠️ No .venv found. Run 'uv sync' in worktree."
    fi

    # uv.lock をコピー
    if [ -f "${SOURCE_PATH}/uv.lock" ]; then
        cp "${SOURCE_PATH}/uv.lock" "${WORKTREE_PATH}/uv.lock"
        echo "✅ Copied uv.lock"
    fi
fi

# Go プロジェクトの場合
if [ -f "${SOURCE_PATH}/go.mod" ]; then
    echo ""
    echo "--- Setting up Go environment ---"

    # Go モジュールキャッシュは GOMODCACHE で共有されるため、
    # 特別な設定は不要
    echo "✅ Go modules cache is shared via GOMODCACHE"
fi

# 共通設定ファイルのコピー
echo ""
echo "--- Copying common config files ---"
for config_file in .editorconfig .prettierrc .prettierignore; do
    if [ -f "${SOURCE_PATH}/${config_file}" ]; then
        cp "${SOURCE_PATH}/${config_file}" "${WORKTREE_PATH}/${config_file}"
        echo "✅ Copied ${config_file}"
    fi
done

echo ""
echo "=== Worktree Setup Complete ==="
echo "Worktree is ready at: ${WORKTREE_PATH}"
