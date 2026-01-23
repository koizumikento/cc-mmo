---
name: gemini-image-gen
description: Gemini CLI で画像を生成する。画像生成タスク時に使用。
---

# Gemini Image Generation Skill

Gemini CLI を使用して画像を生成し、ファイルとして保存するスキル。

## CLI 検出

```bash
# Gemini CLI の確認
command -v gemini >/dev/null 2>&1 && echo "gemini: available" || echo "gemini: not found"

# API キーの確認
[ -n "${GEMINI_API_KEY}" ] && echo "API key: configured" || echo "API key: not set"
```

## 画像生成コマンド

### 基本コマンド

```bash
gemini -p "${PROMPT}" \
  -m gemini-2.5-flash-image \
  --output-format json \
  --sandbox=false
```

### オプション

| オプション | 説明 |
|-----------|------|
| `-p` | プロンプト（画像の説明） |
| `-m` | モデル名（画像生成対応モデル） |
| `--output-format json` | JSON 形式で出力 |
| `--sandbox=false` | サンドボックスを無効化 |

## プロンプトテンプレート

```markdown
Generate an image with the following specifications:

## Description
${USER_PROMPT}

## Parameters
- Aspect Ratio: ${ASPECT_RATIO:-1:1}
- Resolution: ${RESOLUTION:-1K}

## Output Requirements
- Return the image as base64-encoded PNG
- Include the base64 data in your response
```

## パラメータ

### アスペクト比

| 比率 | 説明 | 用途 |
|------|------|------|
| 1:1 | 正方形 | アイコン、アバター、SNS投稿 |
| 16:9 | 横長ワイド | プレゼン、YouTube、バナー |
| 9:16 | 縦長 | モバイル、ストーリー、TikTok |
| 4:3 | 標準 | 写真、スライド |
| 3:2 | 写真比率 | 一眼レフ、プリント |
| 2:3 | 縦長写真 | ポートレート |
| 3:4 | 縦長標準 | タブレット |
| 4:5 | Instagram | SNS投稿 |
| 5:4 | 横長写真 | プリント |
| 21:9 | ウルトラワイド | シネマ、映画バナー |

### 解像度

| 解像度 | 品質 | 用途 |
|--------|------|------|
| 1K | 標準（デフォルト） | Web表示、サムネイル |
| 2K | 高品質 | 印刷、詳細表示 |
| 4K | 最高品質 | プロ制作、大判印刷 |

**注意:** 解像度は大文字で指定（1K, 2K, 4K）

### モデル

| モデル | 特徴 |
|--------|------|
| `gemini-2.5-flash-image` | 高速生成（推奨） |
| `gemini-3-pro-image-preview` | 高品質・詳細生成 |

## 実行パターン

### 単一画像生成

```bash
PROMPT="美しい夕焼けの風景、山と湖"
ASPECT_RATIO="16:9"
RESOLUTION="2K"
MODEL="gemini-2.5-flash-image"

gemini -p "Generate an image: ${PROMPT}. Aspect ratio: ${ASPECT_RATIO}, Resolution: ${RESOLUTION}" \
  -m "${MODEL}" \
  --output-format json \
  --sandbox=false \
  > /tmp/gemini-image-result.json 2>&1
```

### リトライ付き実行

```bash
MAX_RETRY=3
retry_count=0
OUTPUT_FILE="/tmp/gemini-image-result.json"

while [ $retry_count -lt $MAX_RETRY ]; do
  if gemini -p "${PROMPT}" -m gemini-2.5-flash-image --output-format json --sandbox=false > "${OUTPUT_FILE}" 2>&1; then
    # 出力の検証
    if [ -s "${OUTPUT_FILE}" ]; then
      echo "Image generation successful"
      break
    fi
  fi
  retry_count=$((retry_count + 1))
  echo "Retry ${retry_count}/${MAX_RETRY}..."
  sleep 2
done

if [ $retry_count -eq $MAX_RETRY ]; then
  echo "Image generation failed after ${MAX_RETRY} retries"
  exit 1
fi
```

## 出力ハンドリング

### 期待される出力形式

```json
{
  "status": "success",
  "output": {
    "path": "generated-images/20260124143022-sunset-landscape.png",
    "format": "png",
    "aspectRatio": "16:9",
    "resolution": "2K"
  },
  "prompt": "美しい夕焼けの風景",
  "model": "gemini-2.5-flash-image"
}
```

### 出力ファイル命名規則

```
${OUTPUT_DIR}/${TIMESTAMP}-${SANITIZED_PROMPT}.${FORMAT}
```

例:
- `generated-images/20260124143022-sunset-landscape.png`
- `generated-images/20260124150530-logo-design.png`

## エラーハンドリング

### 一般的なエラー

| エラー | 原因 | 対処 |
|--------|------|------|
| `API key not found` | API キー未設定 | `GEMINI_API_KEY` 環境変数を設定 |
| `Rate limit exceeded` | API 制限超過 | 時間をおいてリトライ |
| `Invalid model` | モデル名が不正 | 正しいモデル名を使用 |
| `Content filtered` | 不適切なコンテンツ | プロンプトを修正 |

### リトライポリシー

| 項目 | 値 |
|------|-----|
| 最大リトライ回数 | 3 |
| リトライ間隔 | 2秒 |
| タイムアウト | 60秒 |

## 使用例

### 例1: シンプルな画像生成

```bash
gemini -p "Generate an image: A cute cat sitting on a windowsill" \
  -m gemini-2.5-flash-image \
  --output-format json \
  --sandbox=false
```

### 例2: パラメータ指定

```bash
gemini -p "Generate an image: Corporate logo design, minimalist style. Aspect ratio: 1:1, Resolution: 2K" \
  -m gemini-2.5-flash-image \
  --output-format json \
  --sandbox=false
```

### 例3: 日本語プロンプト

```bash
gemini -p "画像を生成してください: 桜の花が満開の日本庭園、春の朝。アスペクト比: 16:9、解像度: 4K" \
  -m gemini-2.5-flash-image \
  --output-format json \
  --sandbox=false
```

## 依存関係

### 必須

- Gemini CLI（`gemini` コマンド）
- `GEMINI_API_KEY` 環境変数

### 推奨

- jq（JSON 解析用）
- base64（デコード用、Unix 系）
- PowerShell（Windows 環境）

## 注意事項

- 画像生成には API クォータを消費します
- 不適切なコンテンツはセーフティフィルターによりブロックされます
- 高解像度ほど生成に時間がかかります
- 商用利用には Gemini API の利用規約を確認してください
