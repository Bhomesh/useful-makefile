#!/usr/bin/env bash
# ==============================================================================
# Useful-Makefile Multi-Platform Installer Engine
# Supports: Linux (Debian/Ubuntu, Arch/Manjaro, Fedora/RHEL/CentOS, openSUSE, Alpine),
#           macOS (Darwin), and Windows WSL
# Architectures: x86_64 (amd64), aarch64 (arm64)
# ==============================================================================

set -euo pipefail

# ANSI Color codes
if [ -t 1 ]; then
    RED="\033[0;31m"
    GREEN="\033[0;32m"
    YELLOW="\033[1;33m"
    BLUE="\033[0;34m"
    MAGENTA="\033[0;35m"
    CYAN="\033[0;36m"
    BOLD="\033[1m"
    RESET="\033[0m"
else
    RED=""
    GREEN=""
    YELLOW=""
    BLUE=""
    MAGENTA=""
    CYAN=""
    BOLD=""
    RESET=""
fi

log_info()    { echo -e "${CYAN}ℹ️  $*${RESET}"; }
log_step()    { echo -e "${YELLOW}⚙️  $*${RESET}"; }
log_success() { echo -e "${GREEN}✅ $*${RESET}"; }
log_warn()    { echo -e "${YELLOW}⚠️  $*${RESET}"; }
log_error()   { echo -e "${RED}❌ $*${RESET}" >&2; }

# Sudo wrapper
run_sudo() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    elif command -v sudo &>/dev/null; then
        sudo "$@"
    else
        log_warn "Neither root nor sudo available. Attempting direct execution: $*"
        "$@"
    fi
}

# Target install directory for binaries
get_bin_dir() {
    if [ -w /usr/local/bin ] || [ "$(id -u)" -eq 0 ] || command -v sudo &>/dev/null; then
        echo "/usr/local/bin"
    else
        mkdir -p "$HOME/.local/bin"
        echo "$HOME/.local/bin"
    fi
}
BIN_DIR=$(get_bin_dir)

# Platform & Architecture Detection
detect_os() {
    local kernel
    kernel="$(uname -s)"
    case "$kernel" in
        Linux*)   echo "linux" ;;
        Darwin*)  echo "darwin" ;;
        CYGWIN*|MINGW*|MSYS*) echo "windows" ;;
        *)        echo "unknown" ;;
    esac
}

detect_arch() {
    local machine
    machine="$(uname -m)"
    case "$machine" in
        x86_64|amd64)   echo "amd64" ;;
        aarch64|arm64)  echo "arm64" ;;
        armv7l|armhf)   echo "armv7" ;;
        i386|i686)      echo "386" ;;
        *)              echo "$machine" ;;
    esac
}

detect_pkg_mgr() {
    if command -v brew &>/dev/null; then
        echo "brew"
    elif command -v apt-get &>/dev/null; then
        echo "apt"
    elif command -v pacman &>/dev/null; then
        echo "pacman"
    elif command -v dnf &>/dev/null; then
        echo "dnf"
    elif command -v yum &>/dev/null; then
        echo "yum"
    elif command -v zypper &>/dev/null; then
        echo "zypper"
    elif command -v apk &>/dev/null; then
        echo "apk"
    else
        echo "none"
    fi
}

OS="$(detect_os)"
ARCH="$(detect_arch)"
PKG_MGR="$(detect_pkg_mgr)"

# Helper to download file
download_file() {
    local url="$1"
    local dest="$2"
    if command -v curl &>/dev/null; then
        curl -fsSL "$url" -o "$dest"
    elif command -v wget &>/dev/null; then
        wget -q -O "$dest" "$url"
    else
        log_error "Neither curl nor wget is available to download $url"
        return 1
    fi
}

# Helper to install a package via the system package manager
pkg_install() {
    local apt_pkg="${1:-}"
    local brew_pkg="${2:-$apt_pkg}"
    local pacman_pkg="${3:-$apt_pkg}"
    local dnf_pkg="${4:-$apt_pkg}"

    case "$PKG_MGR" in
        brew)
            brew install "$brew_pkg"
            ;;
        apt)
            run_sudo apt-get update -y
            run_sudo apt-get install -y "$apt_pkg"
            ;;
        pacman)
            run_sudo pacman -Sy --noconfirm --needed "$pacman_pkg"
            ;;
        dnf)
            run_sudo dnf install -y "$dnf_pkg"
            ;;
        yum)
            run_sudo yum install -y "$dnf_pkg"
            ;;
        zypper)
            run_sudo zypper --non-interactive install "$dnf_pkg"
            ;;
        apk)
            run_sudo apk add --no-cache "$apt_pkg"
            ;;
        *)
            log_error "No supported package manager found ($PKG_MGR). Please install $apt_pkg manually."
            return 1
            ;;
    esac
}

# Check if command is installed and show version
check_tool() {
    local cmd="$1"
    local name="${2:-$cmd}"
    if command -v "$cmd" &>/dev/null; then
        local version=""
        case "$cmd" in
            kubectl)
                version=$(kubectl version --client 2>/dev/null | head -n1 || echo "installed")
                ;;
            k9s)
                version=$(k9s version 2>/dev/null | grep -i "version:" | head -n1 || echo "installed")
                ;;
            go)
                version=$(go version 2>/dev/null || echo "installed")
                ;;
            minikube)
                version=$(minikube version --short 2>/dev/null || minikube version 2>/dev/null | head -n1 || echo "installed")
                ;;
            *)
                version=$("$cmd" --version 2>/dev/null | head -n1 || "$cmd" -v 2>/dev/null | head -n1 || "$cmd" version 2>/dev/null | head -n1 || echo "installed")
                ;;
        esac
        version=$(echo "$version" | tr '\n' ' ' | sed -e 's/[[:space:]]\+/ /g' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
        echo -e "  ${GREEN}✅ ${name}${RESET} is installed: ${CYAN}${version:0:45}${RESET} ($(command -v "$cmd"))"
        return 0
    else
        echo -e "  ${RED}❌ ${name}${RESET} is not installed"
        return 1
    fi
}

# ==============================================================================
# Tool Installation Functions
# ==============================================================================

install_docker() {
    if command -v docker &>/dev/null; then
        log_success "Docker is already installed ($(docker --version))"
        return 0
    fi
    log_step "Installing Docker on ${OS} via ${PKG_MGR}..."
    case "$PKG_MGR" in
        brew)
            brew install --cask docker
            ;;
        pacman)
            run_sudo pacman -Sy --noconfirm --needed docker docker-compose
            run_sudo systemctl enable --now docker || true
            run_sudo usermod -aG docker "${USER}" || true
            ;;
        dnf|yum)
            run_sudo dnf -y install dnf-plugins-core || true
            run_sudo dnf config-manager --add-repo https://download.docker.com/linux/fedora/docker-ce.repo || true
            run_sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin || run_sudo dnf install -y docker
            run_sudo systemctl enable --now docker || true
            run_sudo usermod -aG docker "${USER}" || true
            ;;
        apt)
            run_sudo apt-get update -y
            run_sudo apt-get install -y ca-certificates curl gnupg lsb-release
            run_sudo mkdir -p /etc/apt/keyrings
            curl -fsSL https://download.docker.com/linux/ubuntu/gpg | run_sudo gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg || \
            curl -fsSL https://download.docker.com/linux/debian/gpg | run_sudo gpg --dearmor --yes -o /etc/apt/keyrings/docker.gpg
            local codename
            codename=$(lsb_release -cs 2>/dev/null || echo "jammy")
            local distro_id
            distro_id=$(lsb_release -is 2>/dev/null | tr '[:upper:]' '[:lower:]' || echo "ubuntu")
            echo "deb [arch=${ARCH} signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/${distro_id} ${codename} stable" | run_sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
            run_sudo apt-get update -y || true
            run_sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin || run_sudo apt-get install -y docker.io
            run_sudo usermod -aG docker "${USER}" || true
            ;;
        *)
            curl -fsSL https://get.docker.com | sh
            ;;
    esac
    log_success "Docker installed successfully!"
}

install_kubectl() {
    if command -v kubectl &>/dev/null; then
        log_success "kubectl is already installed ($(kubectl version --client --short 2>/dev/null || kubectl version --client 2>/dev/null | head -n1))"
        return 0
    fi
    log_step "Installing kubectl (${OS}/${ARCH})..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install kubectl
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed kubectl
    else
        local k8s_ver
        k8s_ver=$(curl -L -s https://dl.k8s.io/release/stable.txt)
        local tmp="/tmp/kubectl"
        download_file "https://dl.k8s.io/release/${k8s_ver}/bin/${OS}/${ARCH}/kubectl" "$tmp"
        chmod +x "$tmp"
        run_sudo mv "$tmp" "${BIN_DIR}/kubectl"
    fi
    log_success "kubectl installed successfully!"
}

install_helm() {
    if command -v helm &>/dev/null; then
        log_success "Helm is already installed ($(helm version --short 2>/dev/null || echo 'installed'))"
        return 0
    fi
    log_step "Installing Helm..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install helm
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed helm
    else
        curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
    fi
    log_success "Helm installed successfully!"
}

install_kind() {
    if command -v kind &>/dev/null; then
        log_success "kind is already installed ($(kind version))"
        return 0
    fi
    log_step "Installing Kind (${OS}/${ARCH})..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install kind
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed kind
    else
        local kind_ver="v0.24.0"
        local tmp="/tmp/kind"
        download_file "https://kind.sigs.k8s.io/dl/${kind_ver}/kind-${OS}-${ARCH}" "$tmp"
        chmod +x "$tmp"
        run_sudo mv "$tmp" "${BIN_DIR}/kind"
    fi
    log_success "Kind installed successfully!"
}

install_minikube() {
    if command -v minikube &>/dev/null; then
        log_success "Minikube is already installed ($(minikube version --short 2>/dev/null || echo 'installed'))"
        return 0
    fi
    log_step "Installing Minikube (${OS}/${ARCH})..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install minikube
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed minikube
    else
        local tmp="/tmp/minikube"
        download_file "https://storage.googleapis.com/minikube/releases/latest/minikube-${OS}-${ARCH}" "$tmp"
        chmod +x "$tmp"
        run_sudo mv "$tmp" "${BIN_DIR}/minikube"
    fi
    log_success "Minikube installed successfully!"
}

install_k9s() {
    if command -v k9s &>/dev/null; then
        log_success "k9s is already installed ($(k9s version --short 2>/dev/null || echo 'installed'))"
        return 0
    fi
    log_step "Installing k9s Kubernetes TUI..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install derailed/k9s/k9s
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed k9s
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/derailed/k9s/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v0.32.7")
        local os_title
        os_title="$(tr '[:lower:]' '[:upper:]' <<< "${OS:0:1}")${OS:1}"
        local arch_name="$ARCH"
        [ "$ARCH" = "amd64" ] && arch_name="amd64"
        [ "$ARCH" = "arm64" ] && arch_name="arm64"
        local tmp_tar="/tmp/k9s.tar.gz"
        download_file "https://github.com/derailed/k9s/releases/download/${tag}/k9s_${os_title}_${arch_name}.tar.gz" "$tmp_tar"
        tar -xzf "$tmp_tar" -C /tmp k9s
        chmod +x /tmp/k9s
        run_sudo mv /tmp/k9s "${BIN_DIR}/k9s"
        rm -f "$tmp_tar"
    fi
    log_success "k9s installed successfully!"
}

install_kubectx() {
    if command -v kubectx &>/dev/null; then
        log_success "kubectx / kubens already installed"
        return 0
    fi
    log_step "Installing kubectx & kubens..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install kubectx
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed kubectx
    else
        download_file "https://raw.githubusercontent.com/ahmetb/kubectx/master/kubectx" "/tmp/kubectx"
        download_file "https://raw.githubusercontent.com/ahmetb/kubectx/master/kubens" "/tmp/kubens"
        chmod +x /tmp/kubectx /tmp/kubens
        run_sudo mv /tmp/kubectx "${BIN_DIR}/kubectx"
        run_sudo mv /tmp/kubens "${BIN_DIR}/kubens"
    fi
    log_success "kubectx and kubens installed successfully!"
}

install_stern() {
    if command -v stern &>/dev/null; then
        log_success "stern is already installed"
        return 0
    fi
    log_step "Installing stern multi-pod log tailer..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install stern
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed stern
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/stern/stern/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v1.31.0")
        local ver="${tag#v}"
        local tmp_tar="/tmp/stern.tar.gz"
        download_file "https://github.com/stern/stern/releases/download/${tag}/stern_${ver}_${OS}_${ARCH}.tar.gz" "$tmp_tar"
        tar -xzf "$tmp_tar" -C /tmp stern
        chmod +x /tmp/stern
        run_sudo mv /tmp/stern "${BIN_DIR}/stern"
        rm -f "$tmp_tar"
    fi
    log_success "stern installed successfully!"
}

install_argocd() {
    if command -v argocd &>/dev/null; then
        log_success "argocd CLI is already installed"
        return 0
    fi
    log_step "Installing ArgoCD CLI (${OS}/${ARCH})..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install argocd
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed argocd
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/argoproj/argo-cd/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v2.12.3")
        local tmp="/tmp/argocd"
        download_file "https://github.com/argoproj/argo-cd/releases/download/${tag}/argocd-${OS}-${ARCH}" "$tmp"
        chmod +x "$tmp"
        run_sudo mv "$tmp" "${BIN_DIR}/argocd"
    fi
    log_success "ArgoCD CLI installed successfully!"
}

install_terraform() {
    if command -v terraform &>/dev/null; then
        log_success "Terraform is already installed ($(terraform version -json 2>/dev/null | grep version | cut -d '"' -f 4 || terraform version | head -n1))"
        return 0
    fi
    log_step "Installing Terraform..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install hashicorp/tap/terraform
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed terraform
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/hashicorp/terraform/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v1.9.8")
        local ver="${tag#v}"
        local tmp_zip="/tmp/terraform.zip"
        download_file "https://releases.hashicorp.com/terraform/${ver}/terraform_${ver}_${OS}_${ARCH}.zip" "$tmp_zip"
        unzip -q -o "$tmp_zip" -d /tmp/
        chmod +x /tmp/terraform
        run_sudo mv /tmp/terraform "${BIN_DIR}/terraform"
        rm -f "$tmp_zip"
    fi
    log_success "Terraform installed successfully!"
}

install_opentofu() {
    if command -v tofu &>/dev/null; then
        log_success "OpenTofu is already installed ($(tofu version | head -n1))"
        return 0
    fi
    log_step "Installing OpenTofu..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install opentofu
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed opentofu
    else
        curl --proto '=https' --tlsv1.2 -fsSL https://get.opentofu.org/install-opentofu.sh -o /tmp/install-opentofu.sh
        chmod +x /tmp/install-opentofu.sh
        /tmp/install-opentofu.sh --install-method standalone || /tmp/install-opentofu.sh --install-method deb
        rm -f /tmp/install-opentofu.sh
    fi
    log_success "OpenTofu installed successfully!"
}

install_terragrunt() {
    if command -v terragrunt &>/dev/null; then
        log_success "Terragrunt is already installed ($(terragrunt --version))"
        return 0
    fi
    log_step "Installing Terragrunt (${OS}/${ARCH})..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install terragrunt
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed terragrunt
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/gruntwork-io/terragrunt/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v0.68.7")
        local tmp="/tmp/terragrunt"
        download_file "https://github.com/gruntwork-io/terragrunt/releases/download/${tag}/terragrunt_${OS}_${ARCH}" "$tmp"
        chmod +x "$tmp"
        run_sudo mv "$tmp" "${BIN_DIR}/terragrunt"
    fi
    log_success "Terragrunt installed successfully!"
}

install_tflint() {
    if command -v tflint &>/dev/null; then
        log_success "TFLint is already installed ($(tflint --version))"
        return 0
    fi
    log_step "Installing TFLint..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install tflint
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed tflint
    else
        curl -s https://raw.githubusercontent.com/terraform-linters/tflint/master/install_linux.sh | bash
    fi
    log_success "TFLint installed successfully!"
}

install_tfsec() {
    if command -v tfsec &>/dev/null; then
        log_success "TFSec is already installed ($(tfsec --version))"
        return 0
    fi
    log_step "Installing TFSec..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install tfsec
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed tfsec-bin || run_sudo pacman -Sy --noconfirm --needed tfsec
    else
        curl -s https://raw.githubusercontent.com/aquasecurity/tfsec/master/scripts/install_linux.sh | bash || true
        [ -f ./tfsec ] && run_sudo mv ./tfsec "${BIN_DIR}/tfsec"
    fi
    log_success "TFSec installed successfully!"
}

install_trivy() {
    if command -v trivy &>/dev/null; then
        log_success "Trivy is already installed ($(trivy --version | head -n1))"
        return 0
    fi
    log_step "Installing Trivy security scanner..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install aquasecurity/trivy/trivy
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed trivy
    else
        curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b "${BIN_DIR}"
    fi
    log_success "Trivy installed successfully!"
}

install_checkov() {
    if command -v checkov &>/dev/null; then
        log_success "Checkov is already installed ($(checkov -v 2>/dev/null || echo 'installed'))"
        return 0
    fi
    log_step "Installing Checkov..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install checkov
    elif command -v pip3 &>/dev/null; then
        pip3 install --user checkov || run_sudo pip3 install checkov
    elif command -v pip &>/dev/null; then
        pip install --user checkov
    else
        pkg_install checkov checkov checkov checkov
    fi
    log_success "Checkov installed successfully!"
}

install_ansible() {
    if command -v ansible &>/dev/null; then
        log_success "Ansible is already installed ($(ansible --version | head -n1))"
        return 0
    fi
    log_step "Installing Ansible..."
    pkg_install ansible ansible ansible ansible
    log_success "Ansible installed successfully!"
}

install_awscli() {
    if command -v aws &>/dev/null; then
        log_success "AWS CLI is already installed ($(aws --version))"
        return 0
    fi
    log_step "Installing AWS CLI (${OS}/${ARCH})..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install awscli
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed aws-cli
    elif [ "$OS" = "linux" ]; then
        local arch_str="x86_64"
        [ "$ARCH" = "arm64" ] && arch_str="aarch64"
        local tmp_zip="/tmp/awscliv2.zip"
        download_file "https://awscli.amazonaws.com/awscli-exe-linux-${arch_str}.zip" "$tmp_zip"
        unzip -q -o "$tmp_zip" -d /tmp/
        run_sudo /tmp/aws/install --update || run_sudo /tmp/aws/install
        rm -rf /tmp/aws "$tmp_zip"
    fi
    log_success "AWS CLI installed successfully!"
}

install_eksctl() {
    if command -v eksctl &>/dev/null; then
        log_success "eksctl is already installed ($(eksctl version))"
        return 0
    fi
    log_step "Installing eksctl..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install eksctl
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed eksctl-bin || run_sudo pacman -Sy --noconfirm --needed eksctl
    else
        local tmp_tar="/tmp/eksctl.tar.gz"
        local os_str
        os_str="$(uname -s)"
        download_file "https://github.com/weaveworks/eksctl/releases/latest/download/eksctl_${os_str}_${ARCH}.tar.gz" "$tmp_tar"
        tar -xzf "$tmp_tar" -C /tmp
        chmod +x /tmp/eksctl
        run_sudo mv /tmp/eksctl "${BIN_DIR}/eksctl"
        rm -f "$tmp_tar"
    fi
    log_success "eksctl installed successfully!"
}

install_gcloud() {
    if command -v gcloud &>/dev/null; then
        log_success "Google Cloud SDK is already installed ($(gcloud --version | head -n1))"
        return 0
    fi
    log_step "Installing Google Cloud SDK..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install --cask google-cloud-sdk
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed google-cloud-cli
    else
        curl https://sdk.cloud.google.com | bash --disable-prompts || true
    fi
    log_success "Google Cloud SDK installation process complete!"
}

install_azure() {
    if command -v az &>/dev/null; then
        log_success "Azure CLI is already installed ($(az version --output tsv 2>/dev/null | head -n1 || az --version | head -n1))"
        return 0
    fi
    log_step "Installing Azure CLI..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install azure-cli
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed azure-cli
    elif [ "$PKG_MGR" = "dnf" ] || [ "$PKG_MGR" = "yum" ]; then
        run_sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
        run_sudo dnf install -y https://packages.microsoft.com/config/rhel/8/packages-microsoft-prod.rpm || true
        run_sudo dnf install -y azure-cli
    else
        curl -sL https://aka.ms/InstallAzureCLIDeb | run_sudo bash || true
    fi
    log_success "Azure CLI installed successfully!"
}

install_lazydocker() {
    if command -v lazydocker &>/dev/null; then
        log_success "lazydocker is already installed"
        return 0
    fi
    log_step "Installing lazydocker..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install jesseduffield/lazydocker/lazydocker
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed lazydocker
    else
        curl https://raw.githubusercontent.com/jesseduffield/lazydocker/master/scripts/install_update_linux.sh | bash
        [ -f "$HOME/.local/bin/lazydocker" ] && run_sudo cp "$HOME/.local/bin/lazydocker" "${BIN_DIR}/" || true
    fi
    log_success "lazydocker installed successfully!"
}

install_dive() {
    if command -v dive &>/dev/null; then
        log_success "dive is already installed"
        return 0
    fi
    log_step "Installing dive container inspector..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install dive
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed dive
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/wagoodman/dive/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v0.12.0")
        local ver="${tag#v}"
        local tmp_tar="/tmp/dive.tar.gz"
        download_file "https://github.com/wagoodman/dive/releases/download/${tag}/dive_${ver}_linux_${ARCH}.tar.gz" "$tmp_tar"
        tar -xzf "$tmp_tar" -C /tmp dive
        chmod +x /tmp/dive
        run_sudo mv /tmp/dive "${BIN_DIR}/dive"
        rm -f "$tmp_tar"
    fi
    log_success "dive installed successfully!"
}

install_fzf() {
    if command -v fzf &>/dev/null; then
        log_success "fzf is already installed ($(fzf --version))"
        return 0
    fi
    log_step "Installing fzf..."
    if [ "$PKG_MGR" != "none" ]; then
        pkg_install fzf fzf fzf fzf
    else
        git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf && ~/.fzf/install --all
    fi
    log_success "fzf installed successfully!"
}

install_ripgrep() {
    if command -v rg &>/dev/null; then
        log_success "ripgrep is already installed ($(rg --version | head -n1))"
        return 0
    fi
    log_step "Installing ripgrep..."
    pkg_install ripgrep ripgrep ripgrep ripgrep
    log_success "ripgrep installed successfully!"
}

install_bat() {
    if command -v bat &>/dev/null || command -v batcat &>/dev/null; then
        log_success "bat is already installed"
        return 0
    fi
    log_step "Installing bat..."
    pkg_install bat bat bat bat
    # Ubuntu packages bat as 'batcat'
    if command -v batcat &>/dev/null && ! command -v bat &>/dev/null; then
        run_sudo ln -sf "$(command -v batcat)" "${BIN_DIR}/bat" || true
    fi
    log_success "bat installed successfully!"
}

install_eza() {
    if command -v eza &>/dev/null; then
        log_success "eza is already installed ($(eza --version | head -n1))"
        return 0
    fi
    log_step "Installing eza (modern ls)..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install eza
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed eza
    elif [ "$PKG_MGR" = "dnf" ]; then
        run_sudo dnf install -y eza
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/eza-community/eza/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v0.20.2")
        local arch_str="x86_64-unknown-linux-gnu"
        [ "$ARCH" = "arm64" ] && arch_str="aarch64-unknown-linux-gnu"
        local tmp_tar="/tmp/eza.tar.gz"
        download_file "https://github.com/eza-community/eza/releases/download/${tag}/eza_${arch_str}.tar.gz" "$tmp_tar"
        tar -xzf "$tmp_tar" -C /tmp
        chmod +x /tmp/eza
        run_sudo mv /tmp/eza "${BIN_DIR}/eza"
        rm -f "$tmp_tar"
    fi
    log_success "eza installed successfully!"
}

install_zoxide() {
    if command -v zoxide &>/dev/null; then
        log_success "zoxide is already installed ($(zoxide --version))"
        return 0
    fi
    log_step "Installing zoxide (smarter cd)..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install zoxide
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed zoxide
    else
        curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
        [ -f "$HOME/.local/bin/zoxide" ] && run_sudo cp "$HOME/.local/bin/zoxide" "${BIN_DIR}/" || true
    fi
    log_success "zoxide installed successfully!"
}

install_lazygit() {
    if command -v lazygit &>/dev/null; then
        log_success "lazygit is already installed ($(lazygit --version))"
        return 0
    fi
    log_step "Installing lazygit..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install jesseduffield/lazygit/lazygit
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed lazygit
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/jesseduffield/lazygit/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v0.44.1")
        local ver="${tag#v}"
        local os_title="Linux"
        [ "$OS" = "darwin" ] && os_title="Darwin"
        local arch_str="x86_64"
        [ "$ARCH" = "arm64" ] && arch_str="arm64"
        local tmp_tar="/tmp/lazygit.tar.gz"
        download_file "https://github.com/jesseduffield/lazygit/releases/download/${tag}/lazygit_${ver}_${os_title}_${arch_str}.tar.gz" "$tmp_tar"
        tar -xzf "$tmp_tar" -C /tmp lazygit
        chmod +x /tmp/lazygit
        run_sudo mv /tmp/lazygit "${BIN_DIR}/lazygit"
        rm -f "$tmp_tar"
    fi
    log_success "lazygit installed successfully!"
}

install_gh() {
    if command -v gh &>/dev/null; then
        log_success "GitHub CLI (gh) is already installed ($(gh --version | head -n1))"
        return 0
    fi
    log_step "Installing GitHub CLI..."
    pkg_install gh gh github-cli gh
    log_success "GitHub CLI installed successfully!"
}

install_jq() {
    if command -v jq &>/dev/null; then
        log_success "jq is already installed ($(jq --version))"
        return 0
    fi
    log_step "Installing jq..."
    pkg_install jq jq jq jq
    log_success "jq installed successfully!"
}

install_yq() {
    if command -v yq &>/dev/null; then
        log_success "yq is already installed ($(yq --version))"
        return 0
    fi
    log_step "Installing yq..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install yq
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed yq
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/mikefarah/yq/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v4.44.3")
        local tmp="/tmp/yq"
        download_file "https://github.com/mikefarah/yq/releases/download/${tag}/yq_${OS}_${ARCH}" "$tmp"
        chmod +x "$tmp"
        run_sudo mv "$tmp" "${BIN_DIR}/yq"
    fi
    log_success "yq installed successfully!"
}

install_starship() {
    if command -v starship &>/dev/null; then
        log_success "Starship prompt is already installed ($(starship --version))"
        return 0
    fi
    log_step "Installing Starship cross-shell prompt..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install starship
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed starship
    else
        curl -sS https://starship.rs/install.sh | sh -s -- -y
    fi
    log_success "Starship installed successfully!"
}

install_sops() {
    if command -v sops &>/dev/null; then
        log_success "sops is already installed"
        return 0
    fi
    log_step "Installing Mozilla sops secrets manager..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install sops
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed sops
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/getsops/sops/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v3.9.1")
        local tmp="/tmp/sops"
        download_file "https://github.com/getsops/sops/releases/download/${tag}/sops-${tag}.${OS}.${ARCH}" "$tmp"
        chmod +x "$tmp"
        run_sudo mv "$tmp" "${BIN_DIR}/sops"
    fi
    log_success "sops installed successfully!"
}

install_age() {
    if command -v age &>/dev/null; then
        log_success "age encryption tool is already installed"
        return 0
    fi
    log_step "Installing age encryption tool..."
    pkg_install age age age age
    log_success "age installed successfully!"
}

install_vault() {
    if command -v vault &>/dev/null; then
        log_success "Vault CLI is already installed ($(vault version))"
        return 0
    fi
    log_step "Installing HashiCorp Vault CLI..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install hashicorp/tap/vault
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed vault
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/hashicorp/vault/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v1.18.0")
        local ver="${tag#v}"
        local tmp_zip="/tmp/vault.zip"
        download_file "https://releases.hashicorp.com/vault/${ver}/vault_${ver}_${OS}_${ARCH}.zip" "$tmp_zip"
        unzip -q -o "$tmp_zip" -d /tmp/
        chmod +x /tmp/vault
        run_sudo mv /tmp/vault "${BIN_DIR}/vault"
        rm -f "$tmp_zip"
    fi
    log_success "Vault CLI installed successfully!"
}

install_zsh() {
    if command -v zsh &>/dev/null; then
        log_success "Zsh is already installed ($(zsh --version))"
    else
        log_step "Installing Zsh..."
        pkg_install zsh zsh zsh zsh
    fi

    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        log_step "Installing Oh My Zsh..."
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended || true
        log_success "Oh My Zsh installed successfully!"
    else
        log_success "Oh My Zsh is already installed."
    fi
}

install_python3() {
    if command -v python3 &>/dev/null; then
        log_success "Python3 is already installed ($(python3 --version))"
        return 0
    fi
    log_step "Installing Python3..."
    pkg_install python3 python python python3
    log_success "Python3 installed successfully!"
}

install_pip() {
    if command -v pip3 &>/dev/null || command -v pip &>/dev/null; then
        log_success "Pip is already installed ($(pip3 --version 2>/dev/null || pip --version))"
        return 0
    fi
    log_step "Installing Pip..."
    pkg_install python3-pip python-pip python-pip python3-pip
    log_success "Pip installed successfully!"
}

install_uv() {
    if command -v uv &>/dev/null; then
        log_success "uv is already installed ($(uv --version))"
        return 0
    fi
    log_step "Installing uv (Astral Python package & tool manager)..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install uv
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed uv
    else
        curl -LsSf https://astral.sh/uv/install.sh | sh
        [ -f "$HOME/.cargo/bin/uv" ] && run_sudo cp "$HOME/.cargo/bin/uv" "${BIN_DIR}/" || true
    fi
    log_success "uv installed successfully!"
}

install_node() {
    if command -v node &>/dev/null; then
        log_success "Node.js is already installed ($(node --version))"
        return 0
    fi
    log_step "Installing Node.js..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install node
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed nodejs npm
    else
        curl -fsSL https://deb.nodesource.com/setup_lts.x | run_sudo -E bash - || true
        pkg_install nodejs nodejs nodejs nodejs
    fi
    log_success "Node.js installed successfully!"
}

install_bun() {
    if command -v bun &>/dev/null; then
        log_success "Bun is already installed ($(bun --version))"
        return 0
    fi
    log_step "Installing Bun runtime..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install oven-sh/bun/bun
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed bun-bin || run_sudo pacman -Sy --noconfirm --needed bun
    else
        curl -fsSL https://bun.sh/install | bash
        [ -f "$HOME/.bun/bin/bun" ] && run_sudo cp "$HOME/.bun/bin/bun" "${BIN_DIR}/" || true
    fi
    log_success "Bun installed successfully!"
}

install_go() {
    if command -v go &>/dev/null; then
        log_success "Go is already installed ($(go version))"
        return 0
    fi
    log_step "Installing Go..."
    pkg_install golang-go go go golang
    log_success "Go installed successfully!"
}

install_rust() {
    if command -v cargo &>/dev/null && command -v rustc &>/dev/null; then
        log_success "Rust is already installed ($(rustc --version))"
        return 0
    fi
    log_step "Installing Rust & Cargo via rustup..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    # shellcheck source=/dev/null
    source "$HOME/.cargo/env" 2>/dev/null || true
    log_success "Rust installed successfully!"
}

install_java() {
    if command -v java &>/dev/null; then
        log_success "Java is already installed ($(java -version 2>&1 | head -n1))"
        return 0
    fi
    log_step "Installing Java OpenJDK..."
    pkg_install default-jdk openjdk jdk-openjdk java-latest-openjdk
    log_success "Java installed successfully!"
}

install_prometheus() {
    if command -v prometheus &>/dev/null; then
        log_success "Prometheus is already installed ($(prometheus --version 2>&1 | head -n1))"
        return 0
    fi
    log_step "Installing Prometheus (${OS}/${ARCH})..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install prometheus
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed prometheus
    else
        local tag
        tag=$(curl -s https://api.github.com/repos/prometheus/prometheus/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v2.54.1")
        local ver="${tag#v}"
        local tmp_tar="/tmp/prom.tar.gz"
        download_file "https://github.com/prometheus/prometheus/releases/download/${tag}/prometheus-${ver}.${OS}-${ARCH}.tar.gz" "$tmp_tar"
        tar -xzf "$tmp_tar" -C /tmp
        run_sudo mv "/tmp/prometheus-${ver}.${OS}-${ARCH}/prometheus" "${BIN_DIR}/"
        run_sudo mv "/tmp/prometheus-${ver}.${OS}-${ARCH}/promtool" "${BIN_DIR}/"
        rm -rf "$tmp_tar" "/tmp/prometheus-${ver}.${OS}-${ARCH}"
    fi
    log_success "Prometheus installed successfully!"
}

install_grafana() {
    if command -v grafana-server &>/dev/null || command -v grafana &>/dev/null; then
        log_success "Grafana is already installed"
        return 0
    fi
    log_step "Installing Grafana..."
    if [ "$PKG_MGR" = "brew" ]; then
        brew install grafana
    elif [ "$PKG_MGR" = "pacman" ]; then
        run_sudo pacman -Sy --noconfirm --needed grafana
    elif [ "$PKG_MGR" = "apt" ]; then
        run_sudo apt-get install -y apt-transport-https software-properties-common wget
        run_sudo mkdir -p /etc/apt/keyrings/
        wget -q -O - https://apt.grafana.com/gpg.key | gpg --dearmor | run_sudo tee /etc/apt/keyrings/grafana.gpg > /dev/null
        echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | run_sudo tee /etc/apt/sources.list.d/grafana.list
        run_sudo apt-get update -y
        run_sudo apt-get install -y grafana
    else
        pkg_install grafana grafana grafana grafana
    fi
    log_success "Grafana installed successfully! Default port: 3000 (admin/admin)"
}

install_thanos() {
    if command -v thanos &>/dev/null; then
        log_success "Thanos is already installed ($(thanos --version 2>&1 | head -n1))"
        return 0
    fi
    log_step "Installing Thanos..."
    local tag
    tag=$(curl -s https://api.github.com/repos/thanos-io/thanos/releases/latest | grep tag_name | cut -d '"' -f 4 || echo "v0.36.1")
    local ver="${tag#v}"
    local tmp_tar="/tmp/thanos.tar.gz"
    download_file "https://github.com/thanos-io/thanos/releases/download/${tag}/thanos-${ver}.${OS}-${ARCH}.tar.gz" "$tmp_tar"
    tar -xzf "$tmp_tar" -C /tmp
    run_sudo mv "/tmp/thanos-${ver}.${OS}-${ARCH}/thanos" "${BIN_DIR}/"
    rm -rf "$tmp_tar" "/tmp/thanos-${ver}.${OS}-${ARCH}"
    log_success "Thanos installed successfully!"
}

install_mysql() {
    if command -v mysql &>/dev/null; then
        log_success "MySQL is already installed ($(mysql --version))"
        return 0
    fi
    log_step "Installing MySQL..."
    pkg_install mysql-server mysql mariadb community-mysql-server
    log_success "MySQL installed successfully!"
}

install_mariadb() {
    if command -v mariadb &>/dev/null; then
        log_success "MariaDB is already installed ($(mariadb --version))"
        return 0
    fi
    log_step "Installing MariaDB..."
    pkg_install mariadb-server mariadb mariadb mariadb-server
    log_success "MariaDB installed successfully!"
}

install_postgres() {
    if command -v psql &>/dev/null; then
        log_success "PostgreSQL is already installed ($(psql --version))"
        return 0
    fi
    log_step "Installing PostgreSQL..."
    pkg_install postgresql postgresql postgresql postgresql-server
    log_success "PostgreSQL installed successfully!"
}

install_redis() {
    if command -v redis-server &>/dev/null || command -v redis-cli &>/dev/null; then
        log_success "Redis is already installed"
        return 0
    fi
    log_step "Installing Redis..."
    pkg_install redis-server redis redis redis
    log_success "Redis installed successfully!"
}

install_nginx() {
    if command -v nginx &>/dev/null; then
        log_success "Nginx is already installed ($(nginx -v 2>&1))"
        return 0
    fi
    log_step "Installing Nginx..."
    pkg_install nginx nginx nginx nginx
    log_success "Nginx installed successfully!"
}

install_apache() {
    if command -v apache2 &>/dev/null || command -v httpd &>/dev/null; then
        log_success "Apache is already installed"
        return 0
    fi
    log_step "Installing Apache..."
    pkg_install apache2 httpd apache httpd
    log_success "Apache installed successfully!"
}

# General simple package wrappers
install_git()      { pkg_install git git git git; }
install_vim()      { pkg_install vim vim vim vim; }
install_curl()     { pkg_install curl curl curl curl; }
install_wget()     { pkg_install wget wget wget wget; }
install_unzip()    { pkg_install unzip unzip unzip unzip; }
install_htop()     { pkg_install htop htop htop htop; }
install_tmux()     { pkg_install tmux tmux tmux tmux; }
install_tree()     { pkg_install tree tree tree tree; }
install_flameshot(){ pkg_install flameshot flameshot flameshot flameshot; }
install_gparted()  { pkg_install gparted "" gparted gparted; }

# Bundles
install_devops_core() {
    log_info "Installing DevOps Core Bundle (Docker, kubectl, helm, terraform, awscli, k9s, kubectx)..."
    install_docker
    install_kubectl
    install_helm
    install_terraform
    install_awscli
    install_k9s
    install_kubectx
    log_success "DevOps Core Bundle complete!"
}

install_k8s_tools() {
    log_info "Installing Kubernetes Master Suite (kubectl, helm, kind, minikube, k9s, kubectx, stern, argocd)..."
    install_kubectl
    install_helm
    install_kind
    install_minikube
    install_k9s
    install_kubectx
    install_stern
    install_argocd
    log_success "Kubernetes Master Suite complete!"
}

install_iac_tools() {
    log_info "Installing IaC & Cloud Security Suite (terraform, opentofu, terragrunt, tflint, tfsec, trivy, checkov, ansible, sops, age)..."
    install_terraform
    install_opentofu
    install_terragrunt
    install_tflint
    install_tfsec
    install_trivy
    install_checkov
    install_ansible
    install_sops
    install_age
    log_success "IaC & Cloud Security Suite complete!"
}

install_modern_cli() {
    log_info "Installing Modern CLI Productivity Suite (fzf, ripgrep, bat, eza, zoxide, lazygit, lazydocker, gh, jq, yq, starship)..."
    install_fzf
    install_ripgrep
    install_bat
    install_eza
    install_zoxide
    install_lazygit
    install_lazydocker
    install_gh
    install_jq
    install_yq
    install_starship
    log_success "Modern CLI Productivity Suite complete!"
}

install_all_tools() {
    log_info "Starting full installation across detected system: ${OS} (${ARCH}) with ${PKG_MGR}..."
    install_devops_core
    install_k8s_tools
    install_iac_tools
    install_modern_cli
    install_python3
    install_pip
    install_node
    install_go
    log_success "Full installation suite finished!"
}

# ==============================================================================
# Dispatcher
# ==============================================================================

ACTION="${1:-help}"

case "$ACTION" in
    # Single tools
    docker)         install_docker ;;
    kubectl)        install_kubectl ;;
    helm)           install_helm ;;
    kind)           install_kind ;;
    minikube)       install_minikube ;;
    k9s)            install_k9s ;;
    kubectx)        install_kubectx ;;
    stern)          install_stern ;;
    argocd)         install_argocd ;;
    terraform)      install_terraform ;;
    opentofu|tofu)  install_opentofu ;;
    terragrunt)     install_terragrunt ;;
    tflint)         install_tflint ;;
    tfsec)          install_tfsec ;;
    trivy)          install_trivy ;;
    checkov)        install_checkov ;;
    ansible)        install_ansible ;;
    awscli|aws)     install_awscli ;;
    eksctl)         install_eksctl ;;
    gcloud)         install_gcloud ;;
    azure|az)       install_azure ;;
    lazydocker)     install_lazydocker ;;
    dive)           install_dive ;;
    fzf)            install_fzf ;;
    ripgrep|rg)     install_ripgrep ;;
    bat)            install_bat ;;
    eza)            install_eza ;;
    zoxide)         install_zoxide ;;
    lazygit)        install_lazygit ;;
    gh)             install_gh ;;
    jq)             install_jq ;;
    yq)             install_yq ;;
    starship)       install_starship ;;
    sops)           install_sops ;;
    age)            install_age ;;
    vault)          install_vault ;;
    zsh)            install_zsh ;;
    python3|python) install_python3 ;;
    pip)            install_pip ;;
    uv)             install_uv ;;
    node)           install_node ;;
    bun)            install_bun ;;
    go|golang)      install_go ;;
    rust|cargo)     install_rust ;;
    java)           install_java ;;
    prometheus)     install_prometheus ;;
    grafana)        install_grafana ;;
    thanos)         install_thanos ;;
    mysql)          install_mysql ;;
    mariadb)        install_mariadb ;;
    postgres|postgresql) install_postgres ;;
    redis)          install_redis ;;
    nginx)          install_nginx ;;
    apache)         install_apache ;;
    git)            install_git ;;
    vim)            install_vim ;;
    curl)           install_curl ;;
    wget)           install_wget ;;
    unzip)          install_unzip ;;
    htop)           install_htop ;;
    tmux)           install_tmux ;;
    tree)           install_tree ;;
    flameshot)      install_flameshot ;;
    gparted)        install_gparted ;;

    # Bundles
    devops-core)    install_devops_core ;;
    k8s-tools)      install_k8s_tools ;;
    iac-tools)      install_iac_tools ;;
    modern-cli)     install_modern_cli ;;
    install_all|all)install_all_tools ;;

    # Inspection
    check)
        shift
        check_tool "$@"
        ;;

    *)
        echo "Usage: $0 <tool_or_bundle>"
        exit 1
        ;;
esac
