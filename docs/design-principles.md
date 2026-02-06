# 設計原則

## 新規プロジェクト: クリーンアーキテクチャ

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

## 既存プロジェクト: 実態把握の優先順位

```
┌─────────────────────────────────────────────────────────────┐
│                  実態把握フェーズ                            │
├─────────────────────────────────────────────────────────────┤
│                                                              │
│  1. ドキュメント層                                           │
│     ├── README.md                                           │
│     ├── docs/                                               │
│     ├── CLAUDE.md / AGENTS.md                               │
│     └── ARCHITECTURE.md / CONTRIBUTING.md                   │
│                                                              │
│  2. テストコード層（実装の仕様書として読む）                 │
│     ├── **/*.test.ts, **/*.spec.ts                          │
│     ├── __tests__/                                          │
│     └── テストの構造 → モジュール境界の理解                 │
│                                                              │
│  3. 型定義層                                                 │
│     ├── types/, @types/                                     │
│     ├── *.d.ts                                              │
│     └── 主要な interface/type → ドメインモデル理解          │
│                                                              │
│  4. 構造層                                                   │
│     ├── ディレクトリ構成                                    │
│     ├── package.json / pyproject.toml 等                    │
│     └── 設定ファイル (tsconfig, eslint, etc)                │
│                                                              │
│  ※ 実装コードは最後（上記で理解してから読む）               │
│                                                              │
└─────────────────────────────────────────────────────────────┘
```

## 推奨ドキュメント構造 (PlantUML)

以下は新規プロジェクトで推奨されるドキュメント構造です。既存プロジェクトでは実態に合わせて適宜調整してください。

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
│   ├── 001-use-clean-arch.md
│   └── 002-auth-strategy.md
│
└── images/                     # 生成されたPNG/SVG
    └── .gitkeep
```
