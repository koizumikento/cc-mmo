#!/bin/bash
#
# cleanup-worktrees.sh
# セッション終了時に孤立した worktree をクリーンアップ
#

set -e

# プロジェクトルートを取得
PROJECT_ROOT="${CLAUDE_PROJECT_ROOT:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}"
WORKTREE_DIR="${PROJECT_ROOT}/.worktree"

# .worktree ディレクトリが存在しない場合は終了
if [ ! -d "$WORKTREE_DIR" ]; then
    exit 0
fi

# 孤立した worktree を検出してクリーンアップ
cleanup_orphaned_worktrees() {
    local count=0

    # git worktree list で登録されている worktree を取得
    while IFS= read -r line; do
        local worktree_path
        worktree_path=$(echo "$line" | awk '{print $1}')

        # .worktree 配下の worktree のみ対象
        if [[ "$worktree_path" == "$WORKTREE_DIR"/* ]]; then
            # ディレクトリが存在しない場合は prune 対象
            if [ ! -d "$worktree_path" ]; then
                echo "[cleanup] 孤立した worktree を検出: $worktree_path"
                ((count++))
            fi
        fi
    done < <(git worktree list 2>/dev/null)

    # 孤立した worktree を削除
    if [ $count -gt 0 ]; then
        echo "[cleanup] git worktree prune を実行中..."
        git worktree prune
        echo "[cleanup] $count 個の孤立した worktree をクリーンアップしました"
    fi
}

# 古い worktree を検出（24時間以上前に作成されたもの）
cleanup_old_worktrees() {
    local count=0
    local current_time
    current_time=$(date +%s)
    local threshold=$((24 * 60 * 60))  # 24時間

    for dir in "$WORKTREE_DIR"/*; do
        if [ -d "$dir" ]; then
            local dir_time
            dir_time=$(stat -f %m "$dir" 2>/dev/null || stat -c %Y "$dir" 2>/dev/null)

            if [ -n "$dir_time" ]; then
                local age=$((current_time - dir_time))

                if [ $age -gt $threshold ]; then
                    local dir_name
                    dir_name=$(basename "$dir")
                    echo "[cleanup] 古い worktree を検出（24時間以上）: $dir_name"

                    # worktree を削除
                    git worktree remove "$dir" --force 2>/dev/null || true
                    ((count++))
                fi
            fi
        fi
    done

    if [ $count -gt 0 ]; then
        echo "[cleanup] $count 個の古い worktree を削除しました"
    fi
}

# 空の .worktree ディレクトリを削除
cleanup_empty_worktree_dir() {
    if [ -d "$WORKTREE_DIR" ] && [ -z "$(ls -A "$WORKTREE_DIR")" ]; then
        rmdir "$WORKTREE_DIR"
        echo "[cleanup] 空の .worktree ディレクトリを削除しました"
    fi
}

# メイン処理
main() {
    echo "[cleanup] worktree クリーンアップを開始..."

    cleanup_orphaned_worktrees
    cleanup_old_worktrees
    cleanup_empty_worktree_dir

    echo "[cleanup] 完了"
}

main
