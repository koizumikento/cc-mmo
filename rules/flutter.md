---
description: Flutter プロジェクトの必須ルール（FVM 使用）
globs: ["**/*.dart", "**/pubspec.yaml", "**/.fvmrc"]
alwaysApply: false
---

# Flutter 開発ルール（FVM 使用）

## パッケージマネージャ

**FVM 経由でのみ Flutter/Dart コマンドを実行**

### 禁止コマンド

以下の直接実行は禁止：

- `flutter pub get`
- `flutter pub add`
- `flutter test`
- `flutter build`
- `dart analyze`
- `dart format`

### 正しいコマンド

| 操作 | コマンド |
|------|----------|
| 依存関係取得 | `fvm flutter pub get` |
| 依存関係追加 | `fvm flutter pub add <package>` |
| 開発依存追加 | `fvm flutter pub add --dev <package>` |
| ビルド（Android） | `fvm flutter build apk` |
| ビルド（iOS） | `fvm flutter build ios` |
| ビルド（Web） | `fvm flutter build web` |
| テスト | `fvm flutter test` |
| 静的解析 | `fvm dart analyze` |
| フォーマット | `fvm dart format .` |
| Lint 自動修正 | `fvm dart fix --apply` |

## FVM セットアップ

### インストール

```bash
# macOS
brew tap leoafarias/fvm
brew install fvm

# その他
dart pub global activate fvm
```

### プロジェクト初期設定

```bash
# Flutter バージョンを設定
fvm use <version>

# .fvmrc が生成される
```

### .fvmrc（チームで共有）

```yaml
flutter: <version>
flutterPath: .fvm/flutter_sdk
```

バージョンはプロジェクトごとに決定する。

### .gitignore に追加

```gitignore
# FVM
.fvm/flutter_sdk

# Flutter/Dart
build/
.dart_tool/
.packages
*.iml
```

## 品質ゲート

### 実行順序

1. **フォーマット確認**
   ```bash
   fvm dart format . --set-exit-if-changed
   ```

2. **静的解析**
   ```bash
   fvm dart analyze
   ```

3. **テスト**
   ```bash
   fvm flutter test
   ```

### 自動修正

```bash
# フォーマット修正
fvm dart format .

# Lint 自動修正
fvm dart fix --apply
```

## analysis_options.yaml

プロジェクトルートに配置：

```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    - prefer_const_constructors
    - prefer_const_declarations
    - avoid_print
    - require_trailing_commas

analyzer:
  errors:
    missing_required_param: error
    missing_return: error
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"
```

## アーキテクチャ推奨

### 状態管理

**Riverpod を推奨**

- コンパイル時安全性
- 低ボイラープレート
- テスタビリティが高い

```yaml
# pubspec.yaml
dependencies:
  flutter_riverpod: ^2.0.0
  riverpod_annotation: ^2.0.0

dev_dependencies:
  riverpod_generator: ^2.0.0
  build_runner: ^2.0.0
```

### ディレクトリ構成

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

## Worktree での注意

- 各 worktree で `fvm flutter pub get` を実行
- `.fvm/flutter_sdk` はシンボリックリンクなので共有される
- `build/` ディレクトリは worktree ごとに生成
