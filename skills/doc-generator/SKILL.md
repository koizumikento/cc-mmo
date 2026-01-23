---
name: doc-generator
description: PlantUML、ADR、API ドキュメントなどのプロジェクトドキュメントを生成する
---

# Document Generator

プロジェクトのドキュメントを自動生成します。PlantUML 図、ADR（Architecture Decision Records）、API 仕様書などを対象とします。

## 生成物

### PlantUML 図

| 種類 | ファイル | 説明 |
|------|----------|------|
| アーキテクチャ | `overview.puml` | 全体アーキテクチャ |
| レイヤー構成 | `clean-arch-layers.puml` | レイヤー依存関係 |
| コンポーネント | `components.puml` | コンポーネント図 |
| ER図 | `er-diagram.puml` | データベース構造 |
| シーケンス | `{feature}-flow.puml` | 機能別フロー |

### ADR (Architecture Decision Records)

```
docs/adr/
├── 000-template.md      # テンプレート
├── 001-use-clean-arch.md
├── 002-auth-strategy.md
└── ...
```

### API ドキュメント

- OpenAPI / Swagger 仕様（`openapi.yaml`）
- エンドポイント一覧

## 推奨ドキュメント構造

```
docs/
├── architecture/
│   ├── overview.puml           # 全体アーキテクチャ
│   ├── clean-arch-layers.puml  # レイヤー依存関係
│   └── components.puml         # コンポーネント図
│
├── database/
│   ├── er-diagram.puml         # ER図
│   └── tables.md               # テーブル定義詳細
│
├── sequences/
│   ├── auth-flow.puml          # 認証フロー
│   └── {feature}-flow.puml     # 機能別シーケンス
│
├── api/
│   └── openapi.yaml            # API仕様（あれば）
│
├── adr/                        # Architecture Decision Records
│   ├── 000-template.md
│   └── 001-*.md
│
└── images/                     # 生成されたPNG/SVG
    └── .gitkeep
```

## 使用方法

### PlantUML 図の生成

```bash
# PlantUML がインストールされている場合
plantuml docs/**/*.puml -o ../images/

# Docker 経由
docker run --rm -v $(pwd):/data plantuml/plantuml docs/**/*.puml
```

### ADR の作成

```bash
# 新しい ADR を作成
cp docs/adr/000-template.md docs/adr/003-new-decision.md
```

## テンプレート

### ADR テンプレート

```markdown
# ADR-{番号}: {タイトル}

## ステータス

提案 / 承認 / 廃止 / 置換

## コンテキスト

決定が必要な背景・状況を記述

## 決定

何を決定したか

## 理由

なぜその決定をしたか

## 結果

決定による影響（良い点・悪い点）
```

### PlantUML コンポーネント図テンプレート

```plantuml
@startuml components
!include https://raw.githubusercontent.com/plantuml-stdlib/C4-PlantUML/master/C4_Component.puml

title コンポーネント図

Container_Boundary(app, "アプリケーション") {
    Component(presentation, "Presentation", "Controllers, Presenters")
    Component(application, "Application", "Use Cases, Ports")
    Component(domain, "Domain", "Entities, Value Objects")
    Component(infrastructure, "Infrastructure", "Repositories, External")
}

Rel(presentation, application, "uses")
Rel(application, domain, "uses")
Rel(infrastructure, application, "implements")

@enduml
```

## 関連スキル

- `clean-arch-scaffold`: ディレクトリ構造生成
- `codebase-reader`: コードベース解析（ドキュメント生成の入力として使用）
