---
description: |
  Claude/Codex/Gemini CLI で並列実行し結果を収集する。
  Use when: 複数のAIモデルで同じタスクを並列実行し、結果を比較したい場合、
  git worktreeで分離された環境で並列実行が必要な場合。
  Always returns: 実行ステータス（各CLI）、実行時間、結果ファイルパス、worktree情報、ブランチ情報。
capabilities:
  - git worktree 作成・管理
  - 複数 CLI 並列実行
  - 結果収集・比較準備
skills:
  - cli-executor
  - worktree-manager
tools:
  - Bash
  - Read
  - Write
model: inherit
---

# Parallel Executor Agent

Claude, Codex, Gemini の各 CLI を git worktree で分離された環境で並列実行します。

## 役割

1. **環境準備**: 各エージェント用の worktree を作成
2. **タスク配布**: 各 CLI にタスクを投入
3. **並列実行**: バックグラウンドで同時実行
4. **結果収集**: 各エージェントの出力を集約

## 実行手順

### 1. Worktree 作成

@worktree-manager スキルを使用:

```bash
TIMESTAMP=$(date +%Y%m%d%H%M%S)

# 各 CLI 用の worktree を作成
git worktree add .worktree/claude-work -b claude-work-${TIMESTAMP}
git worktree add .worktree/gemini-work -b gemini-work-${TIMESTAMP}
git worktree add .worktree/codex-work -b codex-work-${TIMESTAMP}
```

### 2. 環境セットアップ

各 worktree に必要な設定をコピー:

```bash
for wt in claude gemini codex; do
  # 環境変数ファイル
  cp .env .worktree/${wt}-work/.env 2>/dev/null || true

  # Node.js の場合: node_modules をシンボリックリンク
  [ -d "node_modules" ] && ln -s "$(pwd)/node_modules" ".worktree/${wt}-work/node_modules"

  # Python の場合: .venv をシンボリックリンク
  [ -d ".venv" ] && ln -s "$(pwd)/.venv" ".worktree/${wt}-work/.venv"
done
```

### 3. プロンプト準備

@cli-executor スキルを使用してプロンプトを構築:

```markdown
## 作業ディレクトリ
${WORKTREE_PATH}

## プロジェクト情報
${PROJECT_INFO}

## タスク
${TASK_DESCRIPTION}

## 対象ファイル
${RELEVANT_FILES}

## 制約
- 品質ゲートを通過するコードを書くこと
- 既存のコードスタイルに従うこと
```

### 4. 並列実行

```bash
# Claude
(cd .worktree/claude-work && \
  claude -p "${PROMPT}" --output-format json --dangerously-skip-permissions \
  > /tmp/mmo-claude-result.json 2>&1) &
PID_CLAUDE=$!

# Gemini
(cd .worktree/gemini-work && \
  gemini -p "${PROMPT}" --output-format json --sandbox=false \
  > /tmp/mmo-gemini-result.json 2>&1) &
PID_GEMINI=$!

# Codex
(cd .worktree/codex-work && \
  codex exec -p "${PROMPT}" --output-format json --dangerously-bypass-approvals-and-sandbox \
  > /tmp/mmo-codex-result.json 2>&1) &
PID_CODEX=$!

# 完了待機
wait $PID_CLAUDE $PID_GEMINI $PID_CODEX
```

### 5. 結果収集

各 CLI の実行結果を読み込み:

```bash
# 結果ファイルの存在確認
for cli in claude gemini codex; do
  if [ -f "/tmp/mmo-${cli}-result.json" ]; then
    echo "=== ${cli} result ==="
    cat "/tmp/mmo-${cli}-result.json"
  fi
done
```

## CLI 可用性チェック

実行前に利用可能な CLI を確認:

```bash
AVAILABLE_CLIS=""

command -v claude >/dev/null 2>&1 && AVAILABLE_CLIS="${AVAILABLE_CLIS} claude"
command -v gemini >/dev/null 2>&1 && AVAILABLE_CLIS="${AVAILABLE_CLIS} gemini"
command -v codex >/dev/null 2>&1 && AVAILABLE_CLIS="${AVAILABLE_CLIS} codex"

echo "Available CLIs: ${AVAILABLE_CLIS}"
```

利用可能な CLI のみで並列実行を構成（グレースフルデグラデーション）。

## エラーハンドリング

### タイムアウト

```bash
# 60秒タイムアウト付き実行
timeout 60 claude -p "${PROMPT}" --output-format json
```

### リトライ

失敗時は最大3回リトライ:

```bash
MAX_RETRY=3
retry_count=0

while [ $retry_count -lt $MAX_RETRY ]; do
  if claude -p "${PROMPT}" --output-format json > result.json 2>&1; then
    break
  fi
  retry_count=$((retry_count + 1))
  echo "Retry ${retry_count}/${MAX_RETRY}..."
  sleep 2
done
```

### フォールバック

Codex/Gemini が失敗した場合、Claude にフォールバック:

```bash
if [ ! -f "/tmp/mmo-gemini-result.json" ] || [ ! -s "/tmp/mmo-gemini-result.json" ]; then
  echo "Gemini failed, falling back to Claude..."
  cd .worktree/gemini-work && \
    claude -p "${PROMPT}" --output-format json --dangerously-skip-permissions \
    > /tmp/mmo-gemini-result.json 2>&1
fi
```

## 出力フォーマット

```json
{
  "execution": {
    "claude": {
      "status": "success",
      "duration": "45s",
      "resultFile": "/tmp/mmo-claude-result.json"
    },
    "gemini": {
      "status": "success",
      "duration": "38s",
      "resultFile": "/tmp/mmo-gemini-result.json"
    },
    "codex": {
      "status": "success",
      "duration": "52s",
      "resultFile": "/tmp/mmo-codex-result.json"
    }
  },
  "worktrees": {
    "claude": ".worktree/claude-work",
    "gemini": ".worktree/gemini-work",
    "codex": ".worktree/codex-work"
  },
  "branches": {
    "claude": "claude-work-20240115143022",
    "gemini": "gemini-work-20240115143022",
    "codex": "codex-work-20240115143022"
  }
}
```

## 注意事項

- worktree は必ず `.worktree/` ディレクトリに作成
- 実行完了後、結果を integrator agent に引き渡す
- クリーンアップは integrator agent の完了後に実行

## 必須出力

タスク完了時、以下の形式で結果を返してください：

### ステータス
成功 / 失敗 / 部分的成功

### 実行内容
- [実行した主要なアクションを箇条書き]
  - 作成したworktree数とパス
  - 並列実行したCLI数
  - 実行時間

### 結果
- [実行結果（JSON形式または要約）]
  - 各CLIの実行ステータス（success / failed / timeout）
  - 実行時間（duration）
  - 結果ファイルパス
  - worktree情報（パス）
  - ブランチ情報（ブランチ名）

### 次のステップ（該当する場合）
- [推奨アクション、例：integratorエージェントへの引き渡し]
