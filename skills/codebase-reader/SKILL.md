---
name: codebase-reader
description: コードベースの構造と設計を解析する。既存プロジェクトの実態把握時に使用。
---

# Codebase Reader

コードベースの構造を解析し、タスク実行に必要なコンテキストを提供します。

## 解析の優先順位

既存プロジェクトを理解する際の読解順序：

```
1. ドキュメント層     → プロジェクトの意図を理解
2. テストコード層     → 仕様・振る舞いを理解
3. 型定義層          → ドメインモデルを理解
4. 構造層            → アーキテクチャを理解
5. 実装コード        → 上記で理解してから読む
```

## 解析対象

### 1. ドキュメント層

| ファイル | 内容 |
|----------|------|
| `README.md` | プロジェクト概要 |
| `docs/` | 詳細ドキュメント |
| `CLAUDE.md` | Claude 用コンテキスト |
| `AGENTS.md` | エージェント設定 |
| `GEMINI.md` | Gemini 用コンテキスト |
| `ARCHITECTURE.md` | アーキテクチャ説明 |
| `CONTRIBUTING.md` | 開発ガイドライン |

```bash
# ドキュメントファイル検索
find . -maxdepth 2 -name "*.md" -type f 2>/dev/null
```

### 2. テストコード層

| パターン | フレームワーク |
|----------|---------------|
| `**/*.test.ts` | Jest/Vitest |
| `**/*.spec.ts` | Jest/Vitest |
| `__tests__/` | Jest 規約 |
| `test_*.py` | pytest |
| `*_test.py` | pytest |
| `*_test.go` | Go test |

```bash
# テストファイル検索
find . -name "*.test.ts" -o -name "*.spec.ts" -o -name "test_*.py" -o -name "*_test.go" 2>/dev/null | head -20
```

**テストから読み取れる情報:**
- モジュールの境界
- 公開インターフェース
- 期待される振る舞い
- エッジケース

### 3. 型定義層

| パターン | 内容 |
|----------|------|
| `types/` | 型定義ディレクトリ |
| `@types/` | 型定義パッケージ |
| `*.d.ts` | TypeScript 型定義 |
| `models/` | データモデル |
| `entities/` | ドメインエンティティ |

```bash
# 型定義ファイル検索
find . -name "*.d.ts" -o -name "types" -type d -o -name "models" -type d 2>/dev/null | head -20
```

**型から読み取れる情報:**
- ドメインモデル
- データ構造
- API コントラクト

### 4. 構造層

```bash
# ディレクトリ構造
ls -la
tree -L 2 -d 2>/dev/null || find . -type d -maxdepth 2

# 設定ファイル
ls package.json pyproject.toml go.mod tsconfig.json .eslintrc* 2>/dev/null
```

## 出力フォーマット

```markdown
## プロジェクト概要

- **言語**: TypeScript
- **フレームワーク**: Next.js
- **アーキテクチャ**: Clean Architecture

## ディレクトリ構造

```
src/
├── app/           # Next.js App Router
├── components/    # React コンポーネント
├── lib/           # コアビジネスロジック
│   ├── domain/    # ドメイン層
│   ├── application/ # アプリケーション層
│   └── infrastructure/ # インフラ層
└── types/         # 型定義
```

## 主要エントリーポイント

- `src/app/page.tsx` - メインページ
- `src/lib/api.ts` - API クライアント
- `src/lib/services/` - ビジネスロジック

## 観察されたパターン

- Repository パターン (`src/lib/repositories/`)
- Service 層 (`src/lib/services/`)
- DTO 使用 (`src/types/dto/`)

## 依存関係

### 主要な依存
- next: ^14.0.0
- react: ^18.0.0
- prisma: ^5.0.0

### 開発依存
- typescript: ^5.0.0
- jest: ^29.0.0
- eslint: ^8.0.0
```

## 解析コマンド

### 依存関係の取得

```bash
# Node.js
cat package.json | jq '{dependencies, devDependencies}'

# Python
cat pyproject.toml

# Go
cat go.mod
```

### コードメトリクス

```bash
# ファイル数
find src -name "*.ts" | wc -l

# 行数（概算）
find src -name "*.ts" -exec wc -l {} + | tail -1
```

### インポート解析

```bash
# 主要なインポートを確認
grep -r "^import" src/ | head -50
```

## コンテキスト構築

解析結果から、AI エージェントに渡すコンテキストを構築：

### 最小コンテキスト
- プロジェクト種別
- 主要ディレクトリ構造
- 使用技術スタック

### タスク関連コンテキスト
- 対象ファイルの内容
- 関連する型定義
- 関連するテストコード

### 拡張コンテキスト
- 全体アーキテクチャ図
- 依存関係グラフ
- API 仕様
