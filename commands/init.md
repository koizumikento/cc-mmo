---
description: プロジェクトに AGENTS.md テンプレートを生成
---

# /mmo:init - 初期化

プロジェクトに cc-mmo 用の AGENTS.md テンプレートを生成します。

## 使用方法

```
/mmo:init
```

## 実行フロー

```
1. 既存の AGENTS.md の有無を確認
2. 存在する場合は上書き確認
3. テンプレートを生成
4. プロジェクト固有情報の記入をガイド
```

## 実行詳細

1. プロジェクト種別を検出（例: `package.json` / `pyproject.toml` / `go.mod`）
2. 検出結果に基づき、内部テンプレートのプレースホルダーを自動補完
3. リポジトリルートに `AGENTS.md` が存在する場合は上書き確認
4. `AGENTS.md` を生成（補完済みテンプレートを書き込み）
5. 生成後、未補完項目があれば記入を促す

## 出力例

```
AGENTS.md を生成しました。
以下は自動補完済みです:
- Language
- Setup commands

未補完の項目があれば記入してください:
- Project
- Framework
- Database
```

## 生成される AGENTS.md の内容

内部テンプレートをベースに、プロジェクト検出結果を反映して生成します。

### セクション一覧

| セクション | 内容 | 自動補完 |
|-----------|------|---------|
| Project overview | プロジェクト名、言語、フレームワーク | 部分的 |
| Setup commands | インストール、開発サーバー、テスト | ✅ |
| Workflow | cc-mmo の使用宣言とコマンド選択ガイド | ✅ |
| Quality gate | テスト/Lint/型チェックコマンド | ✅ |
| Python rules | uv 必須ルール（Python のみ） | ✅ |
| Directory structure | クリーンアーキテクチャ構造 | - |
| Available skills | 利用可能なスキル一覧 | ✅ |
| Available agents | エージェント一覧と連携フロー | ✅ |

### Workflow セクション（重要）

このセクションにより、Claude は適切なタイミングで cc-mmo コマンドを自動選択します。

```markdown
## Workflow

このプロジェクトでは cc-mmo プラグインを使用します。
タスクに応じて適切なコマンドを自動選択してください:

| タスク種別 | コマンド |
|-----------|---------|
| 機能実装・新機能追加 | /mmo:implement |
| コードレビュー | /mmo:review |
| リファクタリング | /mmo:refactor |
| プロジェクト分析 | /mmo:analyze |
| 設計・図作成 | /mmo:design |
| 単一 CLI 実行 | /mmo:solo |
```

### Available skills セクション

スキルの積極的な活用を促す指示を含めます。

```markdown
## Available Skills

**重要**: 以下のスキルを積極的に活用してください。タスクに該当するスキルがある場合は、必ず `@スキル名` で呼び出してから作業を開始してください。

| スキル | 役割 | 使用タイミング |
|--------|------|---------------|
| @codebase-reader | コードベース構造の解析 | **最初に必ず使用** - プロジェクト理解時 |
| @project-detector | プロジェクト種別検出 | 言語/FW/ツールの特定時 |
| @clean-arch-scaffold | クリーンアーキテクチャ構造の生成 | 新規プロジェクト作成時 |
| @doc-generator | PlantUML、ADR、API ドキュメント生成 | 設計・ドキュメント作成時 |
| @quality-checker | テスト/Lint/型チェックの実行 | コード変更後は**必ず実行** |
| @cli-executor | Claude/Gemini/Codex CLI の実行と委譲 | 並列実行・外部 CLI 呼び出し時 |
| @worktree-manager | git worktree の管理 | 並列作業環境の構築時 |
| @diff-analyzer | 複数実装の差分分析・競合検出 | マージ・統合時 |
| @terraform | Terraform CLI 操作 | インフラ変更時 |

### スキル使用ルール

1. **コード理解**: 実装前に `@codebase-reader` でプロジェクト構造を把握する
2. **品質保証**: 変更後は `@quality-checker` で品質チェックを実行する（スキップ禁止）
3. **ドキュメント**: 設計変更時は `@doc-generator` で図やADRを更新する
```

### Available agents セクション

エージェントへの適切な委譲を促す指示を含めます。

```markdown
## Available Agents

**重要**: 複雑なタスクは適切なエージェントに委譲してください。自分で全てをやろうとせず、専門エージェントを活用することで品質と効率が向上します。

| エージェント | 役割 | 委譲すべきタスク |
|-------------|------|-----------------|
| @Analyzer | プロジェクト解析・タスク分解 | 大規模タスクの分解、依存関係の特定 |
| @Parallel-Executor | 並列実行管理 | 複数視点での実装、レビュー |
| @Quality-Guard | 品質検証 | テスト・Lint・型チェックの実行と修正 |
| @Integrator | 結果統合・マージ | 複数実装の比較・統合 |
| @Terraform | インフラ管理 | Terraform による IaC 操作 |

### エージェント連携フロー

複雑なタスクは以下のフローで処理してください:

タスク受付 → @Analyzer（分解） → @Parallel-Executor（並列実装） → @Quality-Guard（品質検証） → @Integrator（統合） → 完了

### 委譲の判断基準

- **単純なタスク**: 直接実行（スキルは活用する）
- **複数ファイルにまたがる実装**: @Analyzer に委譲
- **複数の視点が欲しい**: @Parallel-Executor に委譲
- **品質チェックが必要**: @Quality-Guard に委譲
```

## 注意事項

- 既存の AGENTS.md を誤って上書きしないよう確認プロセスを含める
- 生成後、ユーザーがプロジェクト固有情報を記入すること
