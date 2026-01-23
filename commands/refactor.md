---
description: リファクタリングを claude/gemini/codex で並列実行する
---

# /mmo:refactor - 並列リファクタリング

リファクタリングを Claude/Codex/Gemini で並列実行し、結果を統合します。

## 使用方法

```
/mmo:refactor <リファクタリング対象と方針>
```

### 例

```
/mmo:refactor src/auth/ を Clean Architecture に移行
/mmo:refactor UserService クラスを小さな関数に分割
/mmo:refactor 認証ロジックの重複を解消
/mmo:refactor API レスポンスの型定義を統一
```

## リファクタリング戦略

| 戦略 | 説明 | 用途 |
|------|------|------|
| extract | 共通コードをモジュールに抽出 | 重複解消 |
| modernize | モダンなパターン/構文に更新 | 技術的負債解消 |
| optimize | パフォーマンス最適化 | 速度改善 |
| cleanup | デッドコード削除、命名改善 | 可読性向上 |
| restructure | アーキテクチャ変更 | 構造改善 |

## 実行フロー

```
1. 対象コードの分析
   - 現状の構造把握
   - リファクタリング計画策定
     │
     ▼
2. Worktree 作成
   ┌────────────────────────────────────┐
   │  .worktree/claude-work             │
   │  .worktree/gemini-work             │
   │  .worktree/codex-work              │
   └────────────────────────────────────┘
     │
     ▼
3. 並列リファクタリング
   ┌───────────┐  ┌───────────┐  ┌───────────┐
   │  Claude   │  │  Gemini   │  │  Codex    │
   │ 設計重視  │  │  型重視   │  │ シンプル  │
   └─────┬─────┘  └─────┬─────┘  └─────┬─────┘
         │              │              │
         └──────────────┼──────────────┘
                        │
                        ▼
4. 品質ゲート（各 worktree）
   - テスト: 既存テストがパスすることを確認
   - Lint: コードスタイル準拠
   - 型チェック: 型エラーなし
     │
     ▼
5. 結果統合
   - 3つのリファクタリング案を比較
   - 最適な方を選択またはハイブリッド
```

## リファクタリング原則

### 安全なリファクタリング

1. **既存テストを通す**: リファクタリング後も全テストがパス
2. **外部インターフェース維持**: 公開 API は変更しない
3. **段階的変更**: 大きな変更は小さなステップに分割
4. **ロールバック可能**: いつでも元に戻せる状態を維持

### 各エージェントの特徴

| エージェント | 強み | アプローチ |
|-------------|------|-----------|
| Claude | 設計・アーキテクチャ | 抽象化、パターン適用 |
| Gemini | 型安全性 | 厳密な型定義、インターフェース設計 |
| Codex | シンプルさ | 簡潔なコード、直接的な実装 |

## 出力フォーマット

```markdown
## リファクタリング結果

### 対象
`src/auth/` ディレクトリを Clean Architecture に移行

### 実行サマリー
- Claude: ✅ 成功 (完全な層分離を実装)
- Gemini: ✅ 成功 (厳密な型定義を追加)
- Codex: ✅ 成功 (シンプルな構造に再編成)

### 品質チェック
| Worktree | テスト | Lint | 型チェック |
|----------|--------|------|-----------|
| Claude | ✅ 42/42 | ✅ | ✅ |
| Gemini | ✅ 42/42 | ✅ | ✅ |
| Codex | ✅ 42/42 | ✅ | ✅ |

---

### 比較

#### ディレクトリ構造

**Claude**
```
src/auth/
├── domain/
│   ├── entities/User.ts
│   └── value-objects/Email.ts
├── application/
│   ├── use-cases/LoginUseCase.ts
│   └── ports/UserRepository.ts
├── infrastructure/
│   └── PrismaUserRepository.ts
└── presentation/
    └── AuthController.ts
```

**Gemini**
```
src/auth/
├── types/
│   ├── User.ts
│   ├── Credentials.ts
│   └── AuthResult.ts
├── services/
│   └── AuthService.ts
├── repositories/
│   └── UserRepository.ts
└── controllers/
    └── AuthController.ts
```

**Codex**
```
src/auth/
├── login.ts
├── logout.ts
├── register.ts
├── types.ts
└── utils.ts
```

#### 評価

| 観点 | Claude | Gemini | Codex |
|------|--------|--------|-------|
| 拡張性 | ◎ | ○ | △ |
| 型安全性 | ○ | ◎ | ○ |
| シンプルさ | △ | ○ | ◎ |
| テスタビリティ | ◎ | ○ | ○ |

### 推奨

**Claude の実装を推奨**

理由:
- Clean Architecture の原則に最も忠実
- 依存性の方向が適切（内側への依存のみ）
- 将来の機能追加が容易

ただし、Gemini の型定義は参考にして統合することを推奨。

---

### 変更差分（Claude 案）

```diff
-// Before: src/auth/login.ts
-export async function login(email: string, password: string) {
-  const user = await db.user.findUnique({ where: { email } });
-  if (!user || !await bcrypt.compare(password, user.passwordHash)) {
-    throw new Error('Invalid credentials');
-  }
-  return { user, token: jwt.sign({ userId: user.id }, SECRET) };
-}

+// After: src/auth/application/use-cases/LoginUseCase.ts
+export class LoginUseCase {
+  constructor(private userRepository: UserRepository) {}
+
+  async execute(credentials: Credentials): Promise<AuthResult> {
+    const user = await this.userRepository.findByEmail(credentials.email);
+    if (!user) {
+      throw new UserNotFoundError();
+    }
+    if (!await user.verifyPassword(credentials.password)) {
+      throw new InvalidPasswordError();
+    }
+    return new AuthResult(user, this.generateToken(user));
+  }
+}
```

この変更を適用しますか？ [Claude / Gemini / Codex / ハイブリッド]
```

## 注意事項

- リファクタリング前に既存テストがパスすることを確認
- リファクタリング後も全テストがパスすることを確認
- 外部に公開されている API の変更は慎重に行う
- Python プロジェクトでは uv のみ使用可能
