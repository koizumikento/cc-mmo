---
description: コードレビューを gemini/codex で並列実行する
---

# /mmo:review - 並列コードレビュー

コードレビューを Gemini/Codex で並列実行し、結果を統合します。

## 使用方法

```
/mmo:review [対象ファイル or PR番号 or ブランチ名]
```

### 例

```
/mmo:review                           # 最新の変更をレビュー
/mmo:review src/auth/login.ts         # 特定ファイルをレビュー
/mmo:review #123                      # PR #123 をレビュー
/mmo:review feature/user-auth         # ブランチの変更をレビュー
```

## レビュー観点

並列で以下の観点からレビューを実行:

| 観点 | 担当 | チェック項目 |
|------|------|-------------|
| セキュリティ | Gemini | インジェクション、認証、暗号化 |
| パフォーマンス | Codex | N+1、メモリリーク、最適化 |
| 保守性 | Gemini | コード品質、パターン、可読性 |
| テスト | Codex | カバレッジ、エッジケース |

## 実行フロー

```
1. レビュー対象の特定
   - ファイル/PR/ブランチの変更を取得
     │
     ▼
2. 並列レビュー実行
   ┌────────────┐    ┌────────────┐
   │   Gemini   │    │   Codex    │
   │ セキュリティ│    │ パフォーマンス│
   │   保守性   │    │   テスト   │
   └──────┬─────┘    └──────┬─────┘
          │                 │
          └────────┬────────┘
                   │
                   ▼
3. 結果統合
   - 重複排除
   - 優先度付け
   - 統合レポート作成
```

## レビュー対象の特定

### 未指定の場合

```bash
# ステージされた変更 + 未ステージの変更
git diff HEAD

# または直近のコミット
git diff HEAD~1
```

### ファイル指定の場合

```bash
# 指定ファイルの全内容
cat src/auth/login.ts
```

### PR番号指定の場合

```bash
# GitHub CLI で PR の差分を取得
gh pr diff 123
```

### ブランチ指定の場合

```bash
# ブランチと main の差分
git diff main...feature/user-auth
```

## レビュー項目

### セキュリティ

- [ ] SQLインジェクション対策
- [ ] XSS対策
- [ ] CSRF対策
- [ ] 認証・認可の適切な実装
- [ ] 機密情報のハードコーディング
- [ ] 安全でない依存関係

### パフォーマンス

- [ ] N+1 クエリ問題
- [ ] 不要なループ・計算
- [ ] メモリリーク
- [ ] 非効率なアルゴリズム
- [ ] キャッシュ活用

### 保守性

- [ ] コードの可読性
- [ ] 適切な命名
- [ ] 関数の単一責任
- [ ] 重複コード
- [ ] マジックナンバー

### テスト

- [ ] テストカバレッジ
- [ ] エッジケースのテスト
- [ ] モックの適切な使用
- [ ] テストの可読性

## 出力フォーマット

```markdown
## コードレビュー結果

### サマリー
- **レビュー対象**: `src/auth/login.ts`
- **Gemini**: 3件の指摘（Critical: 1, Major: 1, Minor: 1）
- **Codex**: 2件の指摘（Major: 1, Minor: 1）

---

### Critical (必ず修正)

#### [SEC-001] SQLインジェクションの脆弱性
**ファイル**: `src/auth/login.ts:42`
**指摘者**: Gemini

```typescript
// 危険: ユーザー入力を直接クエリに使用
const user = await db.query(`SELECT * FROM users WHERE email = '${email}'`);
```

**推奨修正**:
```typescript
// 安全: パラメータ化クエリを使用
const user = await db.query('SELECT * FROM users WHERE email = $1', [email]);
```

---

### Major (修正推奨)

#### [PERF-001] N+1 クエリ問題
**ファイル**: `src/users/list.ts:15-25`
**指摘者**: Codex

```typescript
// N+1 問題: ループ内でクエリを実行
for (const user of users) {
  user.posts = await db.query('SELECT * FROM posts WHERE user_id = $1', [user.id]);
}
```

**推奨修正**:
```typescript
// JOIN または IN 句で一括取得
const posts = await db.query('SELECT * FROM posts WHERE user_id = ANY($1)', [userIds]);
```

#### [MAINT-001] 関数が複雑すぎる
**ファイル**: `src/auth/login.ts:10-80`
**指摘者**: Gemini

関数 `login()` が70行を超えており、複数の責務を持っています。

**推奨修正**:
- バリデーション処理を `validateCredentials()` に分離
- トークン生成を `generateTokens()` に分離

---

### Minor (改善提案)

#### [MAINT-002] マジックナンバーの使用
**ファイル**: `src/auth/token.ts:5`
**指摘者**: Gemini

```typescript
const TOKEN_EXPIRY = 3600;  // 何の値か不明
```

**推奨修正**:
```typescript
const TOKEN_EXPIRY_SECONDS = 60 * 60;  // 1時間
// または定数ファイルで管理
```

#### [TEST-001] エッジケースのテスト不足
**ファイル**: `tests/auth/login.test.ts`
**指摘者**: Codex

以下のケースがテストされていません:
- 空のパスワード
- 存在しないメールアドレス
- アカウントロック状態

---

### 良い点

- ✅ TypeScript の型定義が適切に使用されている
- ✅ エラーハンドリングが一貫している
- ✅ ログ出力が適切に実装されている
```

## 注意事項

- レビューは読み取り専用で、コードを変更しない
- 指摘事項は重複排除して統合される
- 各指摘には具体的な修正案を含める
- Python プロジェクトでは uv の使用をチェックする
