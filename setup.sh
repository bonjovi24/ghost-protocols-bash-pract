#!/bin/bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Prepare logs directory
mkdir -p "${ROOT_DIR}/logs"

# Make scripts executable
echo "[+] Granting execution permissions..."
chmod +x "${ROOT_DIR}/deploy.sh"

# load utility functions
source "${ROOT_DIR}/util.sh"

check_node_version() {
    node_version=$(node -v | cut -d '.' -f1)
    echo "[+] Checking Node.js version..."
    if [[ ${node_version//v} -le 22 ]]; then
        echo "[-] Node version is less than 22."
    else
        echo "[+] Node version is compatible."
    fi
}

# Install Node.js if missing
detect_and_install_node

# Load nvm in this shell if present (install may have added it without updating PATH)
if [[ -s "${HOME}/.nvm/nvm.sh" ]]; then
    # shellcheck source=/dev/null
    . "${HOME}/.nvm/nvm.sh"
fi

check_node_version

# Install Ansible, Terraform, and Docker if missing
detect_and_install_ansible
detect_and_install_terraform
detect_and_install_docker

echo "[+] Setup finished."
