---
name: diff-analyzer
description: 複数の worktree からの差分を分析し、競合を検出する。統合フェーズで使用。
---

# Diff Analyzer

並列実行した複数エージェントの変更を分析し、マージ戦略を決定します。

## 機能

1. **差分生成**: worktree ブランチからの差分取得
2. **競合検出**: 重複する変更の特定
3. **マージ準備**: 統合戦略の決定

## 差分コマンド

### ブランチ間差分

```bash
# worktree ブランチと main の差分
git diff main...mmo/claude-work-${TIMESTAMP}
git diff main...mmo/gemini-work-${TIMESTAMP}
git diff main...mmo/codex-work-${TIMESTAMP}
```

### 変更ファイル一覧

```bash
# ファイル名のみ
git diff --name-only main...mmo/claude-work-${TIMESTAMP}

# ステータス付き（A=追加、M=変更、D=削除）
git diff --name-status main...mmo/claude-work-${TIMESTAMP}
```

### 統計情報

```bash
# 追加/削除行数
git diff --stat main...mmo/claude-work-${TIMESTAMP}

# 数値のみ
git diff --shortstat main...mmo/claude-work-${TIMESTAMP}
```

## 競合分析

### 重複ファイル検出

```bash
# 各ブランチの変更ファイルを取得
CLAUDE_FILES=$(git diff --name-only main...mmo/claude-work)
GEMINI_FILES=$(git diff --name-only main...mmo/gemini-work)
CODEX_FILES=$(git diff --name-only main...mmo/codex-work)

# 重複チェック
echo "$CLAUDE_FILES" | sort > /tmp/claude-files.txt
echo "$GEMINI_FILES" | sort > /tmp/gemini-files.txt
echo "$CODEX_FILES" | sort > /tmp/codex-files.txt

# 共通ファイル
comm -12 /tmp/claude-files.txt /tmp/gemini-files.txt
```

### 競合分類

| 分類 | 説明 | 対応 |
|------|------|------|
| 競合なし | 変更ファイルが重複しない | 自動マージ可能 |
| 潜在的競合 | ファイルは重複するが行が異なる | 注意してマージ |
| 確定的競合 | 同じ行を変更 | 手動判断が必要 |

### 行レベル競合検出

```bash
# 特定ファイルの詳細差分比較
git show mmo/claude-work:src/auth/login.ts > /tmp/claude-version.ts
git show mmo/gemini-work:src/auth/login.ts > /tmp/gemini-version.ts

# diff で比較
diff /tmp/claude-version.ts /tmp/gemini-version.ts
```

## マージ戦略

### 1. auto-merge（自動マージ）

競合がない場合に使用：

```bash
# 順次マージ
git checkout main
git merge --no-ff mmo/claude-work -m "Merge claude-work"
git merge --no-ff mmo/gemini-work -m "Merge gemini-work"
git merge --no-ff mmo/codex-work -m "Merge codex-work"
```

### 2. propose（提案）

すべての差分をユーザーに提示：

```markdown
## Claude の実装

```diff
${CLAUDE_DIFF}
```

## Gemini の実装

```diff
${GEMINI_DIFF}
```

## Codex の実装

```diff
${CODEX_DIFF}
```

どの実装を採用しますか？
```

### 3. hybrid（ハイブリッド）

ファイルごとに最適な実装を選択：

```markdown
## 統合案

| ファイル | 採用 | 理由 |
|----------|------|------|
| `src/auth/login.ts` | Claude | より包括的なエラー処理 |
| `src/auth/types.ts` | Gemini | より厳密な型定義 |
| `src/utils/validation.ts` | Codex | シンプルで読みやすい |
```

### 4. vote（投票）

相互レビューによる決定：

1. 各実装を他の 2 エージェントがレビュー
2. 多数決で採用する実装を決定
3. 同数の場合は人間が最終判断

## 出力フォーマット

```json
{
  "analysis": {
    "claude": {
      "filesChanged": ["src/auth/login.ts", "src/auth/types.ts"],
      "additions": 42,
      "deletions": 10
    },
    "gemini": {
      "filesChanged": ["src/auth/types.ts", "src/utils/helper.ts"],
      "additions": 35,
      "deletions": 5
    },
    "codex": {
      "filesChanged": ["src/utils/validation.ts"],
      "additions": 20,
      "deletions": 3
    }
  },
  "conflicts": {
    "definite": [],
    "potential": ["src/auth/types.ts"],
    "none": ["src/auth/login.ts", "src/utils/helper.ts", "src/utils/validation.ts"]
  },
  "recommendation": {
    "strategy": "hybrid",
    "mergeOrder": ["claude", "gemini", "codex"],
    "manualReview": ["src/auth/types.ts"]
  }
}
```

## 差分サマリー生成

各エージェントの変更を要約：

```markdown
## 変更サマリー

### Claude
- 認証フローに JWT サポートを追加
- エラーハンドリングを改善
- **変更**: 2ファイル, +42/-10 行

### Gemini
- 型定義を厳密化
- ヘルパー関数を追加
- **変更**: 2ファイル, +35/-5 行

### Codex
- バリデーションユーティリティを実装
- **変更**: 1ファイル, +20/-3 行

### 競合状況
- **確定的競合**: なし
- **潜在的競合**: `src/auth/types.ts`（Claude と Gemini が同じファイルを変更）
```
