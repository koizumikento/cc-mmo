---
description: テストに関する必須ルール
alwaysApply: false
---

# テストルール

## カバレッジ目標

| 対象 | 目標 |
|------|------|
| 新規コード | 80% 以上 |
| 変更コード | 既存カバレッジ以上 |
| クリティカルパス | 100% |

## テスト種別

| 種別 | 必須度 | 説明 |
|------|--------|------|
| 単体テスト | 必須 | 関数・メソッド単位 |
| 統合テスト | 推奨 | モジュール間の連携 |
| E2E テスト | 任意 | ユーザーシナリオ |

## 実行タイミング

- **品質ゲート**: 自動実行（スキップ不可）
- **並列実行**: 各 worktree で実行
- **コミット前**: pre-commit hook で実行

## テストの書き方

### 命名規則

```
test_<対象>_<条件>_<期待結果>
```

例：
- `test_login_with_valid_credentials_returns_token`
- `test_calculate_total_with_empty_list_returns_zero`

### 構造

```python
def test_example():
    # Arrange（準備）
    user = create_test_user()

    # Act（実行）
    result = user.calculate_age()

    # Assert（検証）
    assert result == 25
```

## モック・スタブ

### 使用基準

- 外部 API → モック
- データベース → テスト用 DB またはモック
- ファイルシステム → 一時ディレクトリ

### 注意点

- モックしすぎない（実装に依存したテストになる）
- インターフェースに対してモック

## 並列実行時のテスト

### 独立性

- 各 worktree のテストは独立
- 共有リソースを使用しない
- テストデータは worktree 内で完結

### 結果の評価

- 全 worktree でテストがパスしたもののみ統合対象
- 1つでも失敗 → その worktree は統合対象外
