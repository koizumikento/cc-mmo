---
description: 単一の CLI で実行する
---

# /mmo:solo - 単一エージェント実行

指定した CLI のみでタスクを実行します。

## 使用方法

```
/mmo:solo <cli> <タスク説明>
```

### 引数

- `<cli>`: 使用する CLI（`claude`, `gemini`, `codex`）
- `<タスク説明>`: 実行するタスクの説明

### 例

```
/mmo:solo claude ログイン機能にバリデーションを追加
/mmo:solo gemini APIエンドポイントのエラーハンドリングを改善
/mmo:solo codex ユーザー登録フォームを実装
```

## 実行フロー

```
1. タスク解析
     │
     ▼
2. プロジェクト検出
   - 言語/フレームワーク特定
   - 品質チェックコマンド確認
     │
     ▼
3. Worktree 作成
   - git worktree add .worktree/<cli>-work
   - 設定ファイルコピー
     │
     ▼
4. CLI 実行
   - 指定された CLI でタスク実行
   - 結果を JSON で取得
     │
     ▼
5. 品質ゲート
   - テスト実行
   - Lint 実行
   - 型チェック実行
     │
     ▼
6. 結果レポート
   - 変更差分を表示
   - 品質チェック結果を表示
     │
     ▼
7. マージ確認
   - ユーザーに確認後、main にマージ
   - worktree クリーンアップ
```

## 用途

- **特定モデルの得意分野を活かしたい場合**
  - Claude: 複雑なロジック、アーキテクチャ設計
  - Gemini: 型定義、API 設計
  - Codex: シンプルな実装、ユーティリティ関数

- **デバッグ・検証目的**
  - 特定の CLI の動作確認
  - 並列実行前のテスト

- **コスト最適化**
  - 単純なタスクで並列実行が不要な場合

## 実行詳細

### 1. タスク解析

$ARGUMENTS からタスク説明を抽出:

```
入力: "claude ログイン機能にバリデーションを追加"
CLI: claude
タスク: "ログイン機能にバリデーションを追加"
```

### 2. プロジェクト検出

@project-detector スキルを使用してプロジェクト情報を取得。

### 3. Worktree 作成

@worktree-manager スキルを使用:

```bash
TIMESTAMP=$(date +%Y%m%d%H%M%S)
git worktree add .worktree/claude-work -b claude-work-${TIMESTAMP}
```

### 4. CLI 実行

@cli-executor スキルを使用:

```bash
cd .worktree/claude-work
claude -p "${TASK}" --output-format json --dangerously-skip-permissions
```

### 5. 品質ゲート

@quality-checker スキルを使用:

```bash
# 言語に応じたコマンドを実行
npm test && npm run lint && npx tsc --noEmit
```

### 6. 結果レポート

変更内容と品質チェック結果を表示:

```markdown
## 実行結果

### 変更ファイル
- `src/auth/login.ts` (変更)
- `src/auth/validation.ts` (新規)

### 差分
```diff
+import { validateEmail } from './validation';
+
 export async function login(email: string, password: string) {
+  if (!validateEmail(email)) {
+    throw new Error('Invalid email format');
+  }
   // ...
 }
```

### 品質チェック
- テスト: ✅ パス (42 tests)
- Lint: ✅ パス
- 型チェック: ✅ パス
```

### 7. マージ確認

```markdown
この変更を main ブランチにマージしますか？ [Yes / No]
```

## 注意事項

- 品質ゲートをパスしない場合、マージは実行されない
- Python プロジェクトでは uv のみ使用可能
- CLI が未インストールの場合はエラーを表示
