---
description: 品質ゲートは必須。スキップ不可。
alwaysApply: true
---

# 品質ゲートルール

## 原則

**すべての変更は品質ゲートを通過しなければならない。例外なし。**

## チェック順序

効率的な順序で実行する：

1. **型チェック**（最速、構文エラーを早期検出）
2. **Lint**（スタイルと潜在的問題）
3. **テスト**（機能の正当性、最も時間がかかる）

## 言語別コマンド

### TypeScript

```bash
npx tsc --noEmit      # 型チェック
npm run lint          # Lint
npm test              # テスト
```

### Python

```bash
uv run ty check       # 型チェック
uv run ruff check .   # Lint
uv run pytest         # テスト
```

### Go

```bash
go vet ./...          # 型チェック
golangci-lint run     # Lint
go test ./...         # テスト
```

### Flutter（FVM 使用）

```bash
fvm dart format . --set-exit-if-changed  # フォーマット確認
fvm dart analyze                          # 静的解析
fvm flutter test                          # テスト
```

自動修正：
```bash
fvm dart format .      # フォーマット修正
fvm dart fix --apply   # Lint 自動修正
```

## 失敗時の対応

1. エラー内容を分析
2. 自動修正を試みる（`ruff check --fix`、`eslint --fix` など）
3. 手動修正が必要な場合は修正
4. 再度品質ゲートを実行
5. 最大 3 回リトライ
6. それでも失敗 → ユーザーに報告して判断を仰ぐ

## スキップ禁止

以下は**絶対に使用しない**：

- `--no-verify`（git commit 時）
- `SKIP_TESTS=true` などの環境変数
- `# noqa` の乱用（正当な理由がある場合のみ）
- `// @ts-ignore` の乱用

## 並列実行時の注意

- 各 worktree で独立して品質ゲートを実行
- 1つでも失敗した worktree がある場合、その結果は統合対象外
- 全 worktree がパスした場合のみ Integrator に進む
