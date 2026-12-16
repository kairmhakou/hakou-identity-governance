#!/usr/bin/env bash
set -euo pipefail

GH_OWNER="kairmhakou"
GH_REPO="hakou-identity-governance"

SUB=$(az account show --query id -o tsv)
TENANT=$(az account show --query tenantId -o tsv)

SA_ID=$(az storage account show -n sthakoutfstate01 -g rg-hakou-tfstate --query id -o tsv)

GRAPH=00000003-0000-0000-c000-000000000000

mk_app () {
  local name=$1 app
  app=$(az ad app list --display-name "$name" --query "[0].appId" -o tsv)
  if [[ -z "$app" ]]; then
    app=$(az ad app create --display-name "$name" --sign-in-audience AzureADMyOrg --query appId -o tsv)
  fi
  az ad sp show --id "$app" -o none 2>/dev/null || az ad sp create --id "$app" -o none
  echo "$app"
}

PLAN_APP=$(mk_app "sp-github-hakou-idgov-plan")
APPLY_APP=$(mk_app "sp-github-hakou-idgov-apply")

fic () {
  az ad app federated-credential create --id "$1" --parameters "{
    \"name\": \"$2\",
    \"issuer\": \"https://token.actions.githubusercontent.com\",
    \"subject\": \"$3\",
    \"audiences\": [\"api://AzureADTokenExchange\"]
  }" -o none
}
fic "$PLAN_APP"  "gh-pull-request" "repo:$GH_OWNER/$GH_REPO:pull_request"
fic "$APPLY_APP" "gh-env-production" "repo:$GH_OWNER/$GH_REPO:environment:production"

# Plan (read-only): Group.Read.All, User.Read.All
az ad app permission add --id "$PLAN_APP" --api $GRAPH --api-permissions \
  5b567255-7703-4780-807c-7be8301ae99b=Role df021288-bdef-4463-88db-98f22de89214=Role
# Apply: Group.ReadWrite.All, User.Read.All
az ad app permission add --id "$APPLY_APP" --api $GRAPH --api-permissions \
  62a82d76-70ea-41e2-9197-370581804d09=Role df021288-bdef-4463-88db-98f22de89214=Role
  
PLAN_SP=$(az ad sp show --id "$PLAN_APP" --query id -o tsv)
APPLY_SP=$(az ad sp show --id "$APPLY_APP" --query id -o tsv)

for sp in "$PLAN_SP" "$APPLY_SP"; do
  az role assignment create --assignee-object-id "$sp" --assignee-principal-type ServicePrincipal \
    --role "Storage Blob Data Contributor" --scope "$SA_ID" -o none
done
az role assignment create --assignee-object-id "$PLAN_SP"  --assignee-principal-type ServicePrincipal \
  --role "Reader" --scope "/subscriptions/$SUB" -o none
az role assignment create --assignee-object-id "$APPLY_SP" --assignee-principal-type ServicePrincipal \
  --role "Contributor" --scope "/subscriptions/$SUB" -o none

echo "PLAN_APP=$PLAN_APP  APPLY_APP=$APPLY_APP  TENANT=$TENANT  SUB=$SUB"