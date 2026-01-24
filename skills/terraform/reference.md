# Terraform コマンドリファレンス

詳細なコマンドオプションとプロバイダー設定。

## 基本コマンド

### init

```bash
terraform init                    # 基本初期化
terraform init -upgrade           # プロバイダーアップグレード
terraform init -backend-config="bucket=my-tf-state"  # バックエンド設定
terraform init -input=false       # 非対話モード
```

### validate / fmt

```bash
terraform validate                # 構文検証
terraform validate -json          # JSON出力
terraform fmt -recursive          # 再帰フォーマット
terraform fmt -check -recursive   # CI向けチェック
```

### plan

```bash
terraform plan                    # 基本プラン
terraform plan -out=tfplan        # ファイル保存
terraform plan -var="key=value"   # 変数指定
terraform plan -var-file="prod.tfvars"  # 変数ファイル
terraform plan -target=aws_instance.web  # 特定リソース
terraform plan -json              # JSON出力
```

### apply / destroy

```bash
terraform apply                   # 対話的適用
terraform apply tfplan            # プランファイル適用
terraform apply -auto-approve     # 自動承認（CI/CD向け）
terraform destroy                 # 対話的削除
terraform destroy -target=aws_instance.web  # 特定リソース
```

### output

```bash
terraform output                  # 全出力
terraform output -json            # JSON形式
terraform output -raw instance_ip # 値のみ
```

## ワークスペース

```bash
terraform workspace list          # 一覧
terraform workspace show          # 現在のワークスペース
terraform workspace select prod   # 切替
terraform workspace new staging   # 新規作成
terraform workspace delete old    # 削除
```

## 状態管理

```bash
terraform state list              # リソース一覧
terraform state show aws_instance.web  # 詳細
terraform state mv old new        # 移動
terraform state rm aws_instance.orphaned  # 削除（状態のみ）
terraform state pull > backup.tfstate  # バックアップ
```

## インポート

```bash
# コマンド
terraform import aws_instance.web i-1234567890abcdef0

# 宣言的（推奨）
import {
  to = aws_instance.web
  id = "i-1234567890abcdef0"
}
```

## プロバイダー設定

### AWS

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-northeast-1"
}
```

認証: `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY`, `~/.aws/credentials`, IAM ロール

### GCP

```hcl
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = "my-project-id"
  region  = "asia-northeast1"
}
```

認証: `GOOGLE_APPLICATION_CREDENTIALS`, `gcloud auth application-default login`

### Azure

```hcl
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}
```

認証: `az login`, サービスプリンシパル
