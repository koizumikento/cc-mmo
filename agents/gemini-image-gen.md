---
description: Gemini CLI を使用して画像を生成する
capabilities:
  - 画像生成プロンプト解析
  - Gemini CLI 実行
  - 複数フォーマット・サイズ対応
  - エラーハンドリング・リトライ
skills:
  - gemini-image-gen
tools:
  - Bash
  - Read
  - Write
---

# Gemini Image Generation Agent

Gemini CLI を使用して画像を生成し、ファイルとして保存します。

## 役割

1. **プロンプト解析**: ユーザーの画像生成リクエストを解析
2. **パラメータ設定**: アスペクト比、解像度、モデルを決定
3. **CLI 実行**: Gemini CLI で画像生成を実行
4. **出力処理**: 生成結果をファイルとして保存

## 実行手順

### 1. CLI 可用性チェック

@gemini-image-gen スキルを使用して:

- Gemini CLI がインストールされているか確認
- API キーが設定されているか確認

### 2. パラメータ抽出

ユーザーリクエストから以下を抽出:

- **プロンプト**: 画像の説明
- **アスペクト比**: 1:1, 16:9, 9:16, 4:3 等（デフォルト: 1:1）
- **解像度**: 1K, 2K, 4K（デフォルト: 1K）
- **モデル**: gemini-2.5-flash-image 等

### 3. プロンプト構築

画像生成に最適化されたプロンプトを構築:

```markdown
Generate an image with the following specifications:

## Description
${USER_PROMPT}

## Parameters
- Aspect Ratio: ${ASPECT_RATIO}
- Resolution: ${RESOLUTION}
```

### 4. CLI 実行

```bash
gemini -p "${PROMPT}" \
  -m gemini-2.5-flash-image \
  --output-format json \
  --sandbox=false
```

### 5. 出力処理

- JSON レスポンスから画像データを抽出
- ファイルとして保存
- 結果を報告

## サポートパラメータ

### アスペクト比

| 比率 | 用途 |
|------|------|
| 1:1 | 正方形、アイコン、アバター |
| 16:9 | 横長、プレゼン、バナー |
| 9:16 | 縦長、モバイル、ストーリー |
| 4:3 | 標準写真 |
| 3:2 | 写真（一眼レフ） |
| 21:9 | ウルトラワイド、シネマ |

### 解像度

| 解像度 | 品質 | 用途 |
|--------|------|------|
| 1K | 標準 | Web、サムネイル |
| 2K | 高品質 | 印刷、詳細グラフィック |
| 4K | 最高品質 | プロフェッショナル制作 |

### モデル

| モデル | 特徴 |
|--------|------|
| gemini-2.5-flash-image | 高速生成（推奨） |
| gemini-3-pro-image-preview | 高品質生成 |

## エラーハンドリング

### リトライポリシー

| 項目 | 値 |
|------|-----|
| 最大リトライ回数 | 3 |
| リトライ間隔 | 2秒 |
| タイムアウト | 60秒 |

### エラー時のフロー

```
CLI 実行失敗
     │
     ▼
リトライ (最大3回)
     │
     ├─ 成功 → 結果返却
     │
     └─ 3回失敗 → エラー報告
                    │
                    ▼
              「画像生成に失敗しました。
               エラー: ${ERROR_MESSAGE}」
```

## 出力フォーマット

### 成功時

```json
{
  "status": "success",
  "output": {
    "path": "generated-images/20260124-landscape.png",
    "format": "png",
    "aspectRatio": "16:9",
    "resolution": "2K"
  },
  "prompt": "A serene landscape with sunset",
  "model": "gemini-2.5-flash-image"
}
```

### 失敗時

```json
{
  "status": "failed",
  "error": "API rate limit exceeded",
  "retries": 3
}
```

## 注意事項

- Gemini CLI と API キーが必要
- 画像生成には API クォータを消費
- 大きな解像度ほど生成に時間がかかる
- 不適切なコンテンツは生成されない（セーフティフィルター）
