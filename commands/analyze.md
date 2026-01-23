---
description: プロジェクトの実態把握を行う（Claude のみ）
---

# /mmo:analyze - プロジェクト分析

既存プロジェクトの構造と設計を分析します。

## 使用方法

```
/mmo:analyze [対象ディレクトリ]
```

### 例

```
/mmo:analyze                    # プロジェクト全体を分析
/mmo:analyze src/               # src/ ディレクトリのみ分析
/mmo:analyze src/auth/          # 認証モジュールを分析
```

## 分析フロー

```
1. ドキュメント層の読み取り
   - README.md
   - docs/
   - CLAUDE.md / AGENTS.md / GEMINI.md
   - ARCHITECTURE.md
     │
     ▼
2. テストコード層の読み取り
   - テスト構造からモジュール境界を把握
   - テストケースから仕様を理解
     │
     ▼
3. 型定義層の読み取り
   - types/, @types/
   - *.d.ts
   - interface/type 定義
     │
     ▼
4. 構造層の読み取り
   - ディレクトリ構成
   - 設定ファイル
   - 依存関係
     │
     ▼
5. レポート生成
   - プロジェクト概要
   - アーキテクチャ分析
   - 改善提案（オプション）
```

## 分析項目

### プロジェクト概要

- プロジェクト名・説明
- 言語・フレームワーク
- パッケージマネージャ
- ビルド/テスト/Lint コマンド

### アーキテクチャ分析

- ディレクトリ構造
- レイヤー構成
- 依存関係の方向
- 使用パターン（Repository, Service 等）

### コード品質

- テストカバレッジ（概算）
- 型カバレッジ
- Lint 設定の有無
- ドキュメントの充実度

### 技術スタック

- 主要依存関係
- 開発依存関係
- 外部サービス連携

## 出力フォーマット

```markdown
## プロジェクト分析レポート

### 基本情報

| 項目 | 値 |
|------|-----|
| プロジェクト名 | my-app |
| 言語 | TypeScript |
| フレームワーク | Next.js 14 (App Router) |
| パッケージマネージャ | npm |
| Node.js バージョン | 20.x |

### ディレクトリ構造

```
my-app/
├── src/
│   ├── app/           # Next.js App Router
│   │   ├── api/       # API Routes
│   │   ├── (auth)/    # 認証関連ページ
│   │   └── dashboard/ # ダッシュボード
│   ├── components/    # React コンポーネント
│   │   ├── ui/        # UI プリミティブ
│   │   └── features/  # 機能コンポーネント
│   ├── lib/           # ビジネスロジック
│   │   ├── auth/      # 認証
│   │   ├── db/        # データベース
│   │   └── utils/     # ユーティリティ
│   └── types/         # 型定義
├── tests/             # テストファイル
├── public/            # 静的ファイル
└── prisma/            # Prisma スキーマ
```

### アーキテクチャ

**パターン**: Feature-based Structure with Clean Architecture influences

**レイヤー**:
1. **Presentation** (`src/app/`, `src/components/`)
   - Next.js ページ・API Routes
   - React コンポーネント

2. **Application** (`src/lib/*/services/`)
   - ビジネスロジック
   - ユースケース実装

3. **Domain** (`src/lib/*/models/`, `src/types/`)
   - エンティティ定義
   - 型定義

4. **Infrastructure** (`src/lib/db/`, `prisma/`)
   - データベースアクセス
   - 外部 API 連携

### 依存関係

**主要依存**:
- next: ^14.0.0
- react: ^18.0.0
- @prisma/client: ^5.0.0
- zod: ^3.0.0

**開発依存**:
- typescript: ^5.0.0
- jest: ^29.0.0
- eslint: ^8.0.0
- prettier: ^3.0.0

### 品質設定

| 項目 | 状態 | 設定ファイル |
|------|------|-------------|
| TypeScript | ✅ strict mode | `tsconfig.json` |
| ESLint | ✅ 設定あり | `.eslintrc.js` |
| Prettier | ✅ 設定あり | `.prettierrc` |
| テスト | ✅ Jest | `jest.config.js` |

### テスト構造

```
tests/
├── unit/              # 単体テスト
│   ├── lib/
│   └── components/
├── integration/       # 統合テスト
│   └── api/
└── e2e/              # E2E テスト（Playwright）
    └── auth.spec.ts
```

**カバレッジ概算**: 約 65%

### 発見事項

#### 良い点
- ✅ TypeScript が strict モードで設定されている
- ✅ テスト構造が整理されている
- ✅ Prisma でデータベーススキーマが管理されている

#### 改善提案

1. **テストカバレッジ向上**
   - `src/lib/auth/` のテストが不足
   - エッジケースのテスト追加を推奨

2. **型定義の集約**
   - 型定義が複数箇所に散在
   - `src/types/` に集約を推奨

3. **エラーハンドリング統一**
   - カスタムエラークラスの導入を推奨
   - 一貫したエラーレスポンス形式

4. **ドキュメント追加**
   - API ドキュメント（OpenAPI）の追加を推奨
   - アーキテクチャ決定記録（ADR）の導入

### 次のステップ

1. `/mmo:design` でアーキテクチャ図を生成
2. `/mmo:implement` で改善提案を実装
3. `/mmo:review` で既存コードをレビュー
```

## 注意事項

- 分析は読み取り専用で、コードを変更しない
- 大規模プロジェクトでは分析に時間がかかる場合がある
- 対象ディレクトリを絞ることで分析時間を短縮できる
- Python プロジェクトでは uv 使用の有無をチェックする
