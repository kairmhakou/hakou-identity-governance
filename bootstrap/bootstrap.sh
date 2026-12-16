set -euo pipefail

# Subscription: taken from your current az login context (override with SUB=<id> if needed)
SUB="${SUB:-$(az account show --query id -o tsv)}"
TENANT=$(az account show --query tenantId -o tsv)

LOCATION="${LOCATION:-belgiumcentral}"
RG="rg-hakou-tfstate"
SA="sthakoutfstate01"   # your unique name, never change it after creation
CONTAINERS=(tfstate-10-identity tfstate-20-governance tfstate-30-observability)

echo ">> Target subscription:"
az account show --subscription "$SUB" \
  --query "{name:name, id:id, tenant:tenantId, state:state, user:user.name}" -o table

read -rp "Continue with this subscription? (y/N) " ok
[[ "$ok" == "y" ]] || { echo "Aborted. Run: az account set --subscription <id>"; exit 1; }

az account set --subscription "$SUB"
ME=$(az ad signed-in-user show --query id -o tsv)
SA_ID="/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Storage/storageAccounts/$SA"

echo ">> Using subscription:"
az account show --subscription "$SUB" --query "{name:name, id:id, tenant:tenantId, state:state}" -o table
echo ">> Register Microsoft.Storage provider (needed on new subscriptions)"
az provider register --namespace Microsoft.Storage --subscription "$SUB" --wait -o none
echo ">> Resource group"
az group create -n "$RG" -l "$LOCATION" --subscription "$SUB" \
  --tags project=identity-governance purpose=tfstate -o none
echo ">> Storage account"
az storage account create -n "$SA" -g "$RG" -l "$LOCATION" --subscription "$SUB" \
  --sku Standard_LRS --kind StorageV2 \
  --min-tls-version TLS1_2 --https-only true \
  --allow-blob-public-access false \
  --allow-shared-key-access false -o none
echo ">> Data-plane role for current user"
az role assignment create --assignee "$ME" --subscription "$SUB" \
  --role "Storage Blob Data Contributor" --scope "$SA_ID" -o none || true
echo ">> Versioning + soft delete (30 days)"
az storage account blob-service-properties update -n "$SA" -g "$RG" --subscription "$SUB" \
  --enable-versioning true \
  --enable-delete-retention true --delete-retention-days 30 \
  --enable-container-delete-retention true --container-delete-retention-days 30 -o none
echo ">> Containers (Entra auth), retrying while RBAC propagates"
for c in "${CONTAINERS[@]}"; do
  for i in {1..10}; do
    if az storage container create -n "$c" --account-name "$SA" \
         --subscription "$SUB" --auth-mode login -o none 2>/dev/null; then
      echo "   created/exists: $c"; break
    fi
    echo "   waiting for RBAC ($i/10)..."; sleep 30
  done
done
echo ">> Delete lock"
az lock create -n lock-tfstate -g "$RG" --subscription "$SUB" --lock-type CanNotDelete -o none
echo ">> Verify"
az storage account show -n "$SA" -g "$RG" --subscription "$SUB" \
  --query "{sharedKey:allowSharedKeyAccess, publicBlob:allowBlobPublicAccess, tls:minimumTlsVersion}" -o table
az storage account blob-service-properties show -n "$SA" -g "$RG" --subscription "$SUB" \
  --query "{versioning:isVersioningEnabled, softDeleteDays:deleteRetentionPolicy.days}" -o table