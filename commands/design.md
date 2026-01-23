---
description: 設計・PlantUML 図を生成する（Claude のみ）
---

# /mmo:design - 設計・スキャフォールド

プロジェクトの設計ドキュメントと PlantUML 図を生成します。

## 使用方法

```
/mmo:design <設計対象の説明>
```

### 例

```
/mmo:design ユーザー認証システム
/mmo:design Eコマースの注文管理機能
/mmo:design ブログプラットフォームのAPI
```

## 実行フロー

```
1. 要件分析
   - 機能要件の整理
   - 非機能要件の確認
     │
     ▼
2. アーキテクチャ設計
   - クリーンアーキテクチャに基づく層設計
   - コンポーネント分割
     │
     ▼
3. PlantUML 図生成
   - アーキテクチャ図
   - ER 図
   - シーケンス図
     │
     ▼
4. スキャフォールディング（オプション）
   - ディレクトリ構造生成
   - 基本ファイル生成
```

## 生成物

### ドキュメント構造

```
docs/
├── architecture/
│   ├── overview.puml           # 全体アーキテクチャ
│   ├── clean-arch-layers.puml  # レイヤー依存関係
│   └── components.puml         # コンポーネント図
├── database/
│   ├── er-diagram.puml         # ER 図
│   └── tables.md               # テーブル定義詳細
├── sequences/
│   ├── auth-flow.puml          # 認証フロー
│   └── {feature}-flow.puml     # 機能別シーケンス
├── api/
│   └── openapi.yaml            # API 仕様（あれば）
└── adr/                        # Architecture Decision Records
    └── 001-use-clean-arch.md
```

### PlantUML テンプレート

#### 全体アーキテクチャ

```plantuml
@startuml overview
!include https://raw.githubusercontent.com/plantuml-stdlib/C4-PlantUML/master/C4_Container.puml

title システム概要図

Person(user, "ユーザー")

System_Boundary(app, "アプリケーション") {
    Container(presentation, "Presentation", "Next.js", "UI/API")
    Container(application, "Application", "Use Cases", "ビジネスロジック")
    Container(domain, "Domain", "Entities", "ドメインルール")
    Container(infra, "Infrastructure", "Prisma", "データアクセス")
}

ContainerDb(db, "データベース", "PostgreSQL")

Rel(user, presentation, "利用")
Rel(presentation, application, "呼び出し")
Rel(application, domain, "使用")
Rel(application, infra, "使用")
Rel(infra, db, "読み書き")

@enduml
```

#### ER 図

```plantuml
@startuml er-diagram
!define TABLE(name) entity name << (T,#FFAAAA) >>

title エンティティ関連図

TABLE(users) {
  * id : uuid <<PK>>
  --
  email : varchar(255) <<unique>>
  password_hash : varchar(255)
  created_at : timestamp
  updated_at : timestamp
}

TABLE(posts) {
  * id : uuid <<PK>>
  --
  * user_id : uuid <<FK>>
  title : varchar(255)
  content : text
  status : enum
  created_at : timestamp
}

users ||--o{ posts : "has many"

@enduml
```

#### シーケンス図

```plantuml
@startuml auth-flow
title ログインフロー

actor User
participant "Frontend" as FE
participant "API" as API
participant "AuthService" as Auth
participant "UserRepository" as Repo
database "Database" as DB

User -> FE: メール/パスワード入力
FE -> API: POST /api/auth/login
API -> Auth: login(credentials)
Auth -> Repo: findByEmail(email)
Repo -> DB: SELECT * FROM users
DB --> Repo: user record
Repo --> Auth: User entity
Auth -> Auth: verifyPassword()
Auth --> API: AuthResult (token)
API --> FE: { token, user }
FE --> User: ダッシュボードへ遷移

@enduml
```

## クリーンアーキテクチャ

### ディレクトリ構造

```
src/
├── domain/                 # ドメイン層
│   ├── entities/          # エンティティ
│   │   └── User.ts
│   ├── value-objects/     # 値オブジェクト
│   │   └── Email.ts
│   └── errors/            # ドメインエラー
│       └── DomainError.ts
│
├── application/           # アプリケーション層
│   ├── use-cases/        # ユースケース
│   │   └── LoginUseCase.ts
│   ├── ports/            # ポート（インターフェース）
│   │   └── UserRepository.ts
│   └── dto/              # データ転送オブジェクト
│       └── LoginDto.ts
│
├── infrastructure/        # インフラ層
│   ├── repositories/     # リポジトリ実装
│   │   └── PrismaUserRepository.ts
│   ├── external/         # 外部サービス
│   │   └── EmailService.ts
│   └── config/           # 設定
│       └── database.ts
│
├── presentation/          # プレゼンテーション層
│   ├── controllers/      # コントローラー
│   │   └── AuthController.ts
│   └── presenters/       # プレゼンター
│       └── UserPresenter.ts
│
└── shared/               # 共有
    ├── errors/           # 共通エラー
    └── utils/            # ユーティリティ
```

### 依存関係ルール

```
Presentation → Application → Domain
                    ↓
             Infrastructure

※ 内側のレイヤーは外側に依存しない
※ Infrastructure は Application の Port を実装
```

## 言語別スキャフォールド

### TypeScript/Node.js

```bash
# ディレクトリ作成
mkdir -p src/{domain/{entities,value-objects,errors},application/{use-cases,ports,dto},infrastructure/{repositories,external,config},presentation/{controllers,presenters},shared/{errors,utils}}

# 基本ファイル作成
touch src/domain/entities/.gitkeep
touch src/application/use-cases/.gitkeep
# ...
```

### Python (uv 必須)

```bash
# プロジェクト初期化
uv init

# 依存関係追加
uv add fastapi uvicorn
uv add --dev pytest ruff ty

# ディレクトリ作成
mkdir -p src/{domain/{entities,value_objects,errors},application/{use_cases,ports,dto},infrastructure/{repositories,external,config},presentation/{controllers,presenters},shared/{errors,utils}}
```

### Go

```bash
# モジュール初期化
go mod init example.com/project

# ディレクトリ作成
mkdir -p internal/{domain/{entities,valueobjects,errors},application/{usecases,ports,dto},infrastructure/{repositories,external,config},presentation/{handlers,presenters},shared/{errors,utils}}
```

## 出力例

```markdown
## 設計ドキュメント生成完了

### 生成されたファイル

```
docs/
├── architecture/
│   ├── overview.puml           ← 新規作成
│   ├── clean-arch-layers.puml  ← 新規作成
│   └── components.puml         ← 新規作成
├── database/
│   ├── er-diagram.puml         ← 新規作成
│   └── tables.md               ← 新規作成
└── sequences/
    └── auth-flow.puml          ← 新規作成
```

### プレビュー

#### アーキテクチャ図
[PlantUML プレビューリンク]

#### ER 図
[PlantUML プレビューリンク]

### 次のステップ

1. PlantUML 図をレビュー
2. 必要に応じて修正
3. `/mmo:implement` でスキャフォールディング実行
```

## 注意事項

- 設計は Claude のみで実行（並列実行なし）
- PlantUML 図は `docs/` ディレクトリに生成
- 既存の設計ドキュメントがある場合は上書き確認
- Python プロジェクトでは uv を使用
