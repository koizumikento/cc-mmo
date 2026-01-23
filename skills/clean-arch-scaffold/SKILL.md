---
name: clean-arch-scaffold
description: 新規プロジェクト向けにクリーンアーキテクチャのディレクトリ構造を生成する
---

# Clean Architecture Scaffold

新規プロジェクトのディレクトリ構造をクリーンアーキテクチャに基づいて生成します。

## 対象言語

- TypeScript / JavaScript
- Python
- Go
- Flutter / Dart

## 生成するディレクトリ構造

```
src/
├── domain/           # エンティティ、値オブジェクト
│   ├── entities/
│   └── value-objects/
│
├── application/      # ユースケース、アプリケーションサービス
│   ├── use-cases/
│   └── ports/        # インターフェース定義
│
├── infrastructure/   # 外部依存（DB、API、フレームワーク）
│   ├── repositories/
│   ├── external/
│   └── config/
│
├── presentation/     # UI、CLI、API endpoints
│   ├── controllers/
│   └── presenters/
│
└── shared/           # 横断的関心事
    ├── errors/
    └── utils/

tests/
├── unit/
├── integration/
└── e2e/
```

## 使用方法

### 基本的な使い方

```bash
# プロジェクト種別を検出して適切な構造を生成
# project-detector スキルと連携して動作
```

### 言語別の追加設定

#### TypeScript

```
src/
├── types/            # 型定義
└── @types/           # 外部型定義
```

#### Python

```
src/
├── __init__.py       # 各ディレクトリに配置
└── py.typed          # PEP 561 準拠
```

#### Go

```
internal/             # 非公開パッケージ
├── domain/
├── application/
├── infrastructure/
└── presentation/

cmd/                  # エントリーポイント
└── main.go

pkg/                  # 公開パッケージ（必要に応じて）
```

#### Flutter

```
lib/
├── features/
│   └── <feature>/
│       ├── presentation/
│       │   ├── pages/
│       │   ├── widgets/
│       │   └── providers/
│       ├── domain/
│       │   ├── entities/
│       │   └── repositories/
│       └── data/
│           ├── datasources/
│           └── repositories/
├── core/
│   ├── constants/
│   ├── extensions/
│   ├── utils/
│   └── theme/
└── main.dart
```

## 生成ルール

1. **既存ファイルを上書きしない**
2. **言語固有の設定ファイルも生成**（tsconfig.json, pyproject.toml, go.mod など）
3. **README.md テンプレートを生成**
4. **.gitignore テンプレートを生成**

## 関連スキル

- `project-detector`: プロジェクト種別の検出
- `doc-generator`: ドキュメント生成
