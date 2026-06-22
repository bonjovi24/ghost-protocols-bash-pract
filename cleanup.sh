#!/bin/bash
set -euo pipefail

echo "[INFO] Cleanup started"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cd "$ROOT_DIR/terraform"

terraform destroy -auto-approve

rm -f "$ROOT_DIR/ansible/inventory.ini"

rm -f "$ROOT_DIR/.server-deploy.tgz"
rm -f "$ROOT_DIR/controller/.env"

# TODO: Kill the controller server
pkill -f "[n]ode.*controller\\.js" || true

echo "[INFO] Cleanup completed"