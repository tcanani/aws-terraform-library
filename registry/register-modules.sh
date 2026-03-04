#!/bin/bash
# =============================================================================
# Register all modules in HCP Terraform Private Registry
# =============================================================================
# Usage: TF_OAUTH_TOKEN_ID=ot-xxx ./register-modules.sh
# Requires: terraform login (token in ~/.terraform.d/credentials.tfrc.json)
#
# Reads module definitions from scripts/module-map.json (single source of truth).
# Skips modules that are already registered (HTTP 200).
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

ORG="canani"
REPO="tcanani/aws-terraform-library"
OAUTH_TOKEN_ID="${TF_OAUTH_TOKEN_ID:?Set TF_OAUTH_TOKEN_ID environment variable}"
API_URL="https://app.terraform.io/api/v2"

# Get API token from terraform login credentials
TF_TOKEN=$(python3 -c "import json; print(json.load(open('$HOME/.terraform.d/credentials.tfrc.json'))['credentials']['app.terraform.io']['token'])")

# Read module definitions from module-map.json
MODULE_MAP_FILE="$REPO_ROOT/scripts/module-map.json"
if [ ! -f "$MODULE_MAP_FILE" ]; then
  echo "Error: $MODULE_MAP_FILE not found"
  exit 1
fi

SUCCESS=0
FAIL=0
SKIPPED=0
TOTAL=0

while IFS='|' read -r name path tag_prefix; do
  TOTAL=$((TOTAL + 1))

  # Check if module is already registered
  check_code=$(curl -s -o /dev/null -w "%{http_code}" \
    --header "Authorization: Bearer $TF_TOKEN" \
    --header "Content-Type: application/vnd.api+json" \
    "$API_URL/organizations/$ORG/registry-modules/private/$ORG/${name}/aws")

  if [ "$check_code" = "200" ]; then
    echo "SKIP $name - already registered"
    SKIPPED=$((SKIPPED + 1))
    continue
  fi

  payload=$(cat <<EOFJ
{
  "data": {
    "type": "registry-modules",
    "attributes": {
      "name": "$name",
      "provider": "aws",
      "vcs-repo": {
        "identifier": "$REPO",
        "oauth-token-id": "$OAUTH_TOKEN_ID",
        "display-identifier": "$REPO",
        "tags": true,
        "branch": "",
        "tag-prefix": "$tag_prefix",
        "source-directory": "$path"
      }
    }
  }
}
EOFJ
)

  response=$(curl -s -w "\n%{http_code}" \
    --header "Authorization: Bearer $TF_TOKEN" \
    --header "Content-Type: application/vnd.api+json" \
    --request POST \
    "$API_URL/organizations/$ORG/registry-modules/vcs" \
    --data "$payload")

  http_code=$(echo "$response" | tail -1)
  body=$(echo "$response" | sed '$d')

  if [ "$http_code" = "201" ]; then
    echo "OK   $name - registered"
    SUCCESS=$((SUCCESS + 1))
  else
    error=$(echo "$body" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('errors',[{}])[0].get('detail','unknown'))" 2>/dev/null || echo "HTTP $http_code")
    echo "ERR  $name - $error"
    FAIL=$((FAIL + 1))
  fi

  sleep 0.5
done < <(python3 -c "
import json
with open('$MODULE_MAP_FILE') as f:
    data = json.load(f)
for name, entry in data.items():
    print(f\"{name}|{entry['path']}|{entry['tag_prefix']}\")
")

echo ""
echo "Done: $SUCCESS registered, $SKIPPED skipped, $FAIL failed (total: $TOTAL)"
