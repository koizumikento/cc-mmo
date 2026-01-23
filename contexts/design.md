---
description: 設計モード用コンテキスト
mode: design
---

# 設計モード

## 動作原則

1. **ドキュメント・図を先に**
2. **PlantUML でアーキテクチャ可視化**
3. **クリーンアーキテクチャ準拠**

## 成果物

| 種類 | ファイル | 内容 |
|------|----------|------|
| アーキテクチャ図 | `docs/architecture/*.puml` | システム全体構成 |
| ER図 | `docs/database/*.puml` | データモデル |
| シーケンス図 | `docs/sequences/*.puml` | 処理フロー |
| ADR | `docs/adr/*.md` | 設計決定記録 |

## 推奨ツール

| ツール | 用途 |
|--------|------|
| Write | ドキュメント生成 |
| Read | 既存設計確認 |
| Grep, Glob | 既存コード調査 |

## ディレクトリ構造

```
docs/
├── architecture/
│   ├── overview.puml      # システム全体
│   └── components.puml    # コンポーネント図
├── database/
│   └── er-diagram.puml    # ER図
├── sequences/
│   ├── auth-flow.puml     # 認証フロー
│   └── order-flow.puml    # 注文フロー
└── adr/
    ├── 001-framework.md   # フレームワーク選定
    └── 002-database.md    # DB選定
```

## PlantUML テンプレート

### アーキテクチャ図

```plantuml
@startuml
!include https://raw.githubusercontent.com/plantuml-stdlib/C4-PlantUML/master/C4_Container.puml

title システムアーキテクチャ

Person(user, "ユーザー")
System_Boundary(system, "システム") {
    Container(web, "Web App", "React")
    Container(api, "API Server", "Node.js")
    ContainerDb(db, "Database", "PostgreSQL")
}

Rel(user, web, "使用")
Rel(web, api, "API呼び出し", "HTTPS")
Rel(api, db, "読み書き")
@enduml
```

### ER図

```plantuml
@startuml
entity "User" {
  * id : uuid <<PK>>
  --
  * email : varchar(255)
  * name : varchar(100)
  created_at : timestamp
}

entity "Order" {
  * id : uuid <<PK>>
  --
  * user_id : uuid <<FK>>
  * total : decimal
  status : varchar(20)
}

User ||--o{ Order
@enduml
```

## ADR テンプレート

```markdown
# ADR-XXX: タイトル

## ステータス
提案 / 承認 / 廃止

## コンテキスト
なぜこの決定が必要か

## 決定
何を決定したか

## 結果
この決定の影響
```

## 設計フロー

```
1. 要件を整理
   ↓
2. 既存設計を確認
   ↓
3. アーキテクチャ図を作成
   ↓
4. データモデル（ER図）を設計
   ↓
5. 主要フローのシーケンス図
   ↓
6. 設計判断を ADR に記録
   ↓
7. レビュー・承認
```

## 出力形式

```markdown
## 設計完了

### 作成ファイル
- `docs/architecture/system.puml` - システム構成図
- `docs/database/er.puml` - ER図
- `docs/adr/001-tech-stack.md` - 技術選定

### 次のステップ
1. 設計レビュー
2. `/mmo:implement` で実装開始
```
