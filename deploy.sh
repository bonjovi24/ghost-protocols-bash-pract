#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Starting deployment..."

echo "Prepare the controller server..."

cd "$ROOT_DIR/controller"
# prepare the .env file to set the port of the controller
echo "PORT=3000" > .env
echo "TARGET_PORT=8080" >> .env
npm install

# Run controller in an independent process so Terraform / Ansible continue immediately
mkdir -p "$ROOT_DIR/logs"

# TODO: make sure controller server is running, and next steps (terraform, ansible)
# will not be blocked
nohup npm run start >> "$ROOT_DIR/logs/controller.log" &
echo "Controller started in background (logs: $ROOT_DIR/logs/controller.log)"

# Terraform
echo "Prepare the Terraform infrastructure..."

cd "$ROOT_DIR/terraform"

terraform init
terraform apply -auto-approve

echo "Terraform infrastructure created"

# Ansible
if [ ! -f "$ROOT_DIR/ansible/inventory.ini" ]; then
  echo "Ansible inventory was not generated"
  exit 1
fi

cd "$ROOT_DIR/ansible"

ansible-playbook -i inventory.ini playbook.yml

echo "Ansible configuration completed"