---
name: worktree-manager
description: git worktree の作成・管理・クリーンアップ。並列実行の分離環境構築時に使用。
---

# Worktree Manager

git worktree を使用して、並列 AI エージェント実行のための分離環境を管理します。

## 概要

各 AI エージェント (Claude/Codex/Gemini) は独立した worktree で作業することで、互いの変更が干渉しない安全な並列実行を実現します。

## Worktree 作成

### 基本コマンド

```bash
# タイムスタンプ付きで作成
TIMESTAMP=$(date +%Y%m%d%H%M%S)

# Claude 用 worktree
git worktree add .worktree/claude-work -b claude-work-${TIMESTAMP}

# Gemini 用 worktree
git worktree add .worktree/gemini-work -b gemini-work-${TIMESTAMP}

# Codex 用 worktree
git worktree add .worktree/codex-work -b codex-work-${TIMESTAMP}
```

### 作成後の確認

```bash
git worktree list
```

## Worktree クリーンアップ

### 基本コマンド

```bash
# Worktree 削除
git worktree remove .worktree/claude-work --force
git worktree remove .worktree/gemini-work --force
git worktree remove .worktree/codex-work --force

# 対応するブランチ削除
git branch -D claude-work-${TIMESTAMP}
git branch -D gemini-work-${TIMESTAMP}
git branch -D codex-work-${TIMESTAMP}
```

### 一括クリーンアップ

```bash
# すべての MMO worktree を削除
for wt in .worktree/*-work; do
  [ -d "$wt" ] && git worktree remove "$wt" --force
done

# 孤立した worktree 参照を削除
git worktree prune
```

## 設定ファイルのコピー

Worktree 作成後、以下のファイルをコピーまたはシンボリックリンクする必要があります：

### 環境変数ファイル

```bash
# .env ファイルをコピー
cp .env .worktree/claude-work/.env 2>/dev/null || true
cp .env.local .worktree/claude-work/.env.local 2>/dev/null || true
```

### 依存関係（Node.js）

```bash
# node_modules をシンボリックリンク（高速化のため）
ln -s "$(pwd)/node_modules" .worktree/claude-work/node_modules

# または、npm install を実行
cd .worktree/claude-work && npm install
```

### 依存関係（Python）

```bash
# uv の場合、.venv をシンボリックリンク
ln -s "$(pwd)/.venv" .worktree/claude-work/.venv
```

## 命名規則

| 項目 | 形式 | 例 |
|------|------|-----|
| ディレクトリ | `.worktree/<cli>-work` | `.worktree/claude-work` |
| ブランチ | `<cli>-work-<timestamp>` | `claude-work-20240115143022` |

## .gitignore への追加

プロジェクトの `.gitignore` に以下を追加することを推奨：

```
# MMO worktrees
.worktree/
```

## 実行フロー

1. **作成フェーズ**
   - 現在のブランチから worktree を作成
   - 設定ファイルをコピー
   - 依存関係をセットアップ

2. **実行フェーズ**
   - 各 worktree で AI CLI を実行
   - 変更は各 worktree のブランチにコミット

3. **統合フェーズ**
   - 各ブランチの変更を比較
   - メインブランチにマージ

4. **クリーンアップフェーズ**
   - worktree を削除
   - 一時ブランチを削除

## 注意事項

- worktree は必ず `.worktree/` ディレクトリ内に作成する
- タスク完了後は必ずクリーンアップを実行する
- ブランチ名にはタイムスタンプを含め、衝突を回避する
- `.worktree/` は `.gitignore` に追加して追跡対象外とする
