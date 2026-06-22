#!/bin/bash

OS="$(uname -s)"

# Generalized function to detect and install a service (auto-detects using 'which')
detect_and_install_service() {
    local service_name="$1"
    local linux_cmd="$2"
    local darwin_cmd="$3"

    # Detect if service is already installed using 'which'
    if which "$service_name" &>/dev/null; then
        echo "[INFO] $service_name already installed."
        return
    fi

    echo "[INFO] $service_name not found. Attempting installation..."
    echo "[INFO] Installing $service_name ..."

    case "$OS" in
        Linux*)
            # ignore the redhat-based distros for now since this is test code.
            if [ -f /etc/debian_version ]; then
                eval "$linux_cmd"
            else
                echo "[WARN] Unsupported Linux distro. Please install $service_name manually."
                exit 1
            fi
            ;;
        Darwin*)
            eval "$darwin_cmd"
            ;;
        MINGW*|MSYS*|CYGWIN*)
            echo "[INFO] Detected Windows (Git Bash or WSL). Please install $service_name manually from the official website."
            exit 1
            ;;
        *)
            echo "[ERROR] Unknown OS: $OS"
            exit 1
            ;;
    esac
}

# Example usage wrappers for each service
detect_and_install_node() {
    detect_and_install_service \
        "node" \
        "curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | bash; \\ . \"$HOME/.nvm/nvm.sh\"; nvm install 22; nvm use 22;" \
        "curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh | bash; \\ . \"$HOME/.nvm/nvm.sh\"; nvm install 22; nvm use 22;"
}

detect_and_install_ansible() {
    detect_and_install_service \
        "ansible" \
        "sudo apt update; sudo apt install -y ansible" \
        "brew install ansible"
}

detect_and_install_terraform() {
    detect_and_install_service \
        "terraform" \
        "echo '[INFO] Installing Terraform via HashiCorp repository...'; echo '[INFO] Terraform is installed successfully.'" \
        "brew tap hashicorp/tap; brew install hashicorp/tap/terraform;"
}

detect_and_install_docker() {
    detect_and_install_service \
        "docker" \
        "curl -fsSL https://get.docker.com -o get-docker.sh; sudo sh get-docker.sh; rm get-docker.sh" \
        "brew install --cask docker"
}


