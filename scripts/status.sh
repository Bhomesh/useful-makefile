#!/usr/bin/env bash
# ==============================================================================
# Useful-Makefile Status Checker
# Scans all supported tools and displays installation status & clean versions
# ==============================================================================

set -uo pipefail

if [ -t 1 ]; then
    GREEN="\033[0;32m"
    RED="\033[0;31m"
    YELLOW="\033[1;33m"
    CYAN="\033[0;36m"
    BOLD="\033[1m"
    RESET="\033[0m"
else
    GREEN=""
    RED=""
    YELLOW=""
    CYAN=""
    BOLD=""
    RESET=""
fi

get_cmd_version() {
    local cmd="$1"
    local raw=""
    case "$cmd" in
        kubectl)
            raw=$(kubectl version --client 2>/dev/null | head -n1 || kubectl version --client --short 2>/dev/null || echo "installed")
            ;;
        go)
            raw=$(go version 2>/dev/null || echo "installed")
            ;;
        k9s)
            raw=$(k9s version 2>/dev/null | grep -i "version:" | head -n1 || echo "installed")
            ;;
        minikube)
            raw=$(minikube version --short 2>/dev/null || minikube version 2>/dev/null | head -n1 || echo "installed")
            ;;
        java)
            raw=$(java -version 2>&1 | head -n1 || echo "installed")
            ;;
        nginx)
            raw=$(nginx -v 2>&1 | head -n1 || echo "installed")
            ;;
        apache2|httpd)
            raw=$("$cmd" -v 2>&1 | head -n1 || echo "installed")
            ;;
        redis-server)
            raw=$(redis-server --version 2>&1 | head -n1 || echo "installed")
            ;;
        *)
            raw=$("$cmd" --version 2>/dev/null | head -n1 || "$cmd" -v 2>/dev/null | head -n1 || "$cmd" version 2>/dev/null | head -n1 || echo "installed")
            ;;
    esac

    # Clean up output: replace newlines, multiple spaces, strip quotes
    raw=$(echo "$raw" | tr '\n' ' ' | sed -e 's/[[:space:]]\+/ /g' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
    echo "${raw:0:45}"
}

check_item() {
    local cmd="$1"
    local name="$2"
    local category="${3:-Tool}"

    if command -v "$cmd" &>/dev/null; then
        local ver
        ver=$(get_cmd_version "$cmd")
        printf "  %-22s | %-16s | ${GREEN}%-10s${RESET} | %-45s\n" "$category" "$name" "INSTALLED" "$ver"
    else
        printf "  %-22s | %-16s | ${RED}%-10s${RESET} | %-45s\n" "$category" "$name" "NOT FOUND" "-"
    fi
}

echo -e "\n${BOLD}${CYAN}======================================================================================${RESET}"
echo -e "${BOLD}${CYAN}                      🛠️  Useful-Makefile: Tool Status Audit                          ${RESET}"
echo -e "${BOLD}${CYAN}======================================================================================${RESET}"
printf "  ${BOLD}%-22s | %-16s | %-10s | %-45s${RESET}\n" "CATEGORY" "TOOL" "STATUS" "VERSION / DETAILS"
echo "  -----------------------+------------------+------------+---------------------------------------------"

# Container & K8s
check_item "docker"      "Docker"           "🐳 Container"
check_item "kubectl"     "kubectl"          "🚢 Kubernetes"
check_item "helm"        "Helm"             "🚢 Kubernetes"
check_item "k9s"         "k9s (TUI)"        "🚢 Kubernetes"
check_item "kubectx"     "kubectx"          "🚢 Kubernetes"
check_item "kind"        "Kind"             "🚢 Kubernetes"
check_item "minikube"    "Minikube"         "🚢 Kubernetes"
check_item "argocd"      "ArgoCD CLI"       "🚢 Kubernetes"
check_item "stern"       "Stern"            "🚢 Kubernetes"
check_item "lazydocker"  "lazydocker"       "🐳 Container"
check_item "dive"        "dive"             "🐳 Container"

# Cloud & IaC
check_item "aws"         "AWS CLI"          "☁️  Cloud"
check_item "gcloud"      "Google Cloud"     "☁️  Cloud"
check_item "az"          "Azure CLI"        "☁️  Cloud"
check_item "eksctl"      "eksctl"           "☁️  Cloud"
check_item "terraform"   "Terraform"        "🏗️  IaC"
check_item "tofu"        "OpenTofu"         "🏗️  IaC"
check_item "terragrunt"  "Terragrunt"       "🏗️  IaC"
check_item "ansible"     "Ansible"          "🏗️  IaC"
check_item "tflint"      "TFLint"           "🏗️  IaC"
check_item "tfsec"       "TFSec"            "🔒 Security"
check_item "trivy"       "Trivy"            "🔒 Security"
check_item "checkov"     "Checkov"          "🔒 Security"
check_item "sops"        "SOPS"             "🔒 Security"
check_item "age"         "age"              "🔒 Security"
check_item "vault"       "Vault"            "🔒 Security"

# Modern CLI
check_item "fzf"         "fzf"              "⚡ Modern CLI"
check_item "rg"          "ripgrep"          "⚡ Modern CLI"
check_item "bat"         "bat"              "⚡ Modern CLI"
check_item "eza"         "eza"              "⚡ Modern CLI"
check_item "zoxide"      "zoxide"           "⚡ Modern CLI"
check_item "lazygit"     "lazygit"          "⚡ Modern CLI"
check_item "gh"          "GitHub CLI"       "⚡ Modern CLI"
check_item "jq"          "jq"               "⚡ Modern CLI"
check_item "yq"          "yq"               "⚡ Modern CLI"
check_item "starship"    "Starship"         "⚡ Modern CLI"

# Runtimes & Languages
check_item "python3"     "Python 3"         "🐍 Runtime"
check_item "pip"         "Pip"              "🐍 Runtime"
check_item "uv"          "uv"               "🐍 Runtime"
check_item "node"        "Node.js"          "📦 Runtime"
check_item "npm"         "NPM"              "📦 Runtime"
check_item "bun"         "Bun"              "📦 Runtime"
check_item "go"          "Go"               "🔧 Runtime"
check_item "rustc"       "Rust"             "🔧 Runtime"
check_item "java"        "Java JDK"         "☕ Runtime"

# Monitoring & Databases
check_item "prometheus"  "Prometheus"       "📊 Monitoring"
check_item "grafana-server" "Grafana"       "📊 Monitoring"
check_item "mysql"       "MySQL"            "💾 Database"
check_item "mariadb"     "MariaDB"          "💾 Database"
check_item "psql"        "PostgreSQL"       "💾 Database"
check_item "redis-server" "Redis"           "💾 Database"
check_item "nginx"       "Nginx"            "🌐 Web Server"
check_item "apache2"     "Apache"           "🌐 Web Server"

# Shell & Core Utilities
check_item "zsh"         "Zsh"              "🐚 Shell"
check_item "git"         "Git"              "🧰 Utility"
check_item "vim"         "Vim"              "🧰 Utility"
check_item "tmux"        "Tmux"             "🧰 Utility"
check_item "htop"        "Htop"             "🧰 Utility"
check_item "tree"        "Tree"             "🧰 Utility"
check_item "flameshot"   "Flameshot"        "📸 Desktop"
check_item "gparted"     "GParted"          "💽 System"

echo -e "${BOLD}${CYAN}======================================================================================${RESET}\n"
