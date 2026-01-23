---
description: コードスタイルの統一ルール
alwaysApply: false
---

# コーディングスタイル

## 原則

1. **既存プロジェクトのスタイルに従う**（最優先）
2. 新規プロジェクトはクリーンアーキテクチャを推奨
3. 言語のイディオムを尊重

## 言語別設定

### TypeScript

#### 必須設定

```json
{
  "compilerOptions": {
    "strict": true,
    "noImplicitAny": true,
    "strictNullChecks": true
  }
}
```

#### ツール

- ESLint + Prettier
- TypeScript strict モード

#### スタイル

- `const` 優先（`let` は必要な場合のみ）
- 型注釈は推論できない場合のみ
- `any` 禁止（`unknown` を使用）

### Python

#### ツール

- ruff（Lint + Format）
- 型ヒント必須

#### スタイル

```python
# 型ヒントを付ける
def calculate_total(items: list[Item]) -> int:
    return sum(item.price for item in items)

# dataclass を活用
@dataclass
class User:
    id: int
    name: str
```

### Go

#### ツール

- gofmt（自動フォーマット）
- golangci-lint

#### スタイル

- 標準ライブラリを優先
- エラーは明示的に処理
- インターフェースは小さく

## 共通ルール

### 命名規則

| 対象 | ルール | 例 |
|------|--------|-----|
| 変数・関数 | camelCase / snake_case | `userName`, `user_name` |
| クラス・型 | PascalCase | `UserService` |
| 定数 | UPPER_SNAKE_CASE | `MAX_RETRY_COUNT` |
| ファイル | kebab-case | `user-service.ts` |

### ファイルサイズ

- 目安: 200-400 行
- 上限: 800 行（超える場合は分割を検討）

### 関数サイズ

- 目安: 20-30 行
- 1つの関数は1つの責務のみ
