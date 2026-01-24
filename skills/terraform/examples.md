# Terraform 実行パターン・スクリプト

## 安全な apply フロー

```bash
#!/bin/bash
set -e

terraform init -input=false
terraform validate
terraform plan -out=tfplan -input=false

echo "プランを確認してください。適用する場合は 'yes' を入力:"
read -r CONFIRM

if [ "${CONFIRM}" = "yes" ]; then
  terraform apply tfplan
  rm -f tfplan
else
  rm -f tfplan
  exit 0
fi
```

## ドリフト検出

```bash
#!/bin/bash
set -e

terraform refresh -input=false
PLAN_OUTPUT=$(terraform plan -detailed-exitcode -input=false 2>&1) || EXIT_CODE=$?

case ${EXIT_CODE:-0} in
  0) echo "✅ ドリフトなし" ;;
  2) echo "⚠️ ドリフト検出"; echo "${PLAN_OUTPUT}" ;;
  *) echo "❌ エラー"; echo "${PLAN_OUTPUT}"; exit 1 ;;
esac
```

## ワークスペース切替デプロイ

```bash
#!/bin/bash
set -e

WORKSPACE="${1:-default}"
VAR_FILE="${WORKSPACE}.tfvars"

terraform init -input=false
terraform workspace select "${WORKSPACE}" 2>/dev/null || terraform workspace new "${WORKSPACE}"

if [ -f "${VAR_FILE}" ]; then
  terraform plan -var-file="${VAR_FILE}" -out=tfplan -input=false
else
  terraform plan -out=tfplan -input=false
fi
```

## 状態ロック強制解除

```bash
#!/bin/bash
# ⚠️ 慎重に使用

LOCK_ID="${1}"
[ -z "${LOCK_ID}" ] && echo "Usage: $0 <lock-id>" && exit 1

echo "⚠️ 状態ロックを強制解除します。'force-unlock' と入力:"
read -r CONFIRM

[ "${CONFIRM}" = "force-unlock" ] && terraform force-unlock -force "${LOCK_ID}"
```

## リトライ付き実行

```bash
#!/bin/bash
MAX_RETRY=3
COMMAND="${1:-plan}"

for i in $(seq 1 $MAX_RETRY); do
  terraform "${COMMAND}" -input=false && exit 0
  echo "⚠️ リトライ ${i}/${MAX_RETRY}..."
  sleep 5
done

echo "❌ 失敗"; exit 1
```

## JSON プラン解析

```bash
# プラン保存
terraform plan -out=tfplan
terraform show -json tfplan > plan.json

# 変更抽出
jq '.resource_changes[] | {address: .address, action: .change.actions[0]}' plan.json

# 破壊的変更検出
jq '.resource_changes[] | select(.change.actions[] | contains("delete"))' plan.json
```

## セキュリティチェック

```bash
# センシティブ変数確認
grep -r "sensitive\s*=\s*true" *.tf

# 危険な設定検出
grep -r "0\.0\.0\.0/0" *.tf
grep -E "from_port\s*=\s*0" *.tf
```

## 使用例

### 新規プロジェクト

```bash
mkdir my-infra && cd my-infra
terraform init
terraform validate
```

### 安全なデプロイ

```bash
terraform init
terraform validate
terraform fmt -check
terraform plan -out=tfplan
terraform apply tfplan
```

### 環境別デプロイ

```bash
terraform workspace select production
terraform plan -var-file=production.tfvars -out=tfplan
terraform apply tfplan
```

### 既存リソースインポート

```bash
terraform import aws_s3_bucket.my_bucket my-existing-bucket
```
