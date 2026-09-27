.SILENT:
.DEFAULT_GOAL := help

# ==============================================================================
# Useful-Makefile: The Universal Multi-Platform DevOps & CLI Environment Builder
# Supports: Linux (Debian, Ubuntu, Arch, Manjaro, Fedora, RHEL, openSUSE, Alpine),
#           macOS (Darwin), and Windows WSL
# Architectures: x86_64 (amd64), aarch64 (arm64)
# ==============================================================================

# System Detection
OS   := $(shell uname -s | tr '[:upper:]' '[:lower:]')
ARCH := $(shell uname -m)

# Paths
INSTALLER := bash ./scripts/installer.sh
STATUS    := bash ./scripts/status.sh

# Terminal Colors
RED     := $(shell tput -Txterm setaf 1 2>/dev/null || echo "")
GREEN   := $(shell tput -Txterm setaf 2 2>/dev/null || echo "")
YELLOW  := $(shell tput -Txterm setaf 3 2>/dev/null || echo "")
BLUE    := $(shell tput -Txterm setaf 4 2>/dev/null || echo "")
MAGENTA := $(shell tput -Txterm setaf 5 2>/dev/null || echo "")
CYAN    := $(shell tput -Txterm setaf 6 2>/dev/null || echo "")
BOLD    := $(shell tput bold 2>/dev/null || echo "")
RESET   := $(shell tput sgr0 2>/dev/null || echo "")

# ==============================================================================
# 📖 Help & Discovery
# ==============================================================================

.PHONY: help status check list info
help:
	@echo "$(BOLD)$(CYAN)╔══════════════════════════════════════════════════════════════════════════════╗$(RESET)"
	@echo "$(BOLD)$(CYAN)║                  🛠️   USEFUL-MAKEFILE : DEVOPS TOOLKIT                      ║$(RESET)"
	@echo "$(BOLD)$(CYAN)╚══════════════════════════════════════════════════════════════════════════════╝$(RESET)"
	@echo "Detected Environment: $(GREEN)$(OS)$(RESET) | Architecture: $(GREEN)$(ARCH)$(RESET)"
	@echo ""
	@echo "$(BOLD)$(YELLOW)🚀 QUICK START & STATUS$(RESET)"
	@echo "  $(CYAN)make status$(RESET)           Audit all tools and display installation status & versions"
	@echo "  $(CYAN)make devops-core$(RESET)      Install Docker, kubectl, Helm, Terraform, AWS CLI, k9s, kubectx"
	@echo "  $(CYAN)make k8s-tools$(RESET)        Install full Kubernetes stack (kubectl, Helm, Kind, Minikube, k9s...)"
	@echo "  $(CYAN)make iac-tools$(RESET)        Install Terraform, OpenTofu, Terragrunt, TFLint, Trivy, Checkov..."
	@echo "  $(CYAN)make modern-cli$(RESET)       Install modern productivity CLI (fzf, ripgrep, bat, eza, zoxide...)"
	@echo "  $(CYAN)make install_all$(RESET)      Run automated installation across all major suites"
	@echo ""
	@echo "$(BOLD)$(YELLOW)📦 SUITE & CATEGORY TARGETS$(RESET)"
	@echo "  $(CYAN)make devops-core$(RESET)      Core DevOps essentials"
	@echo "  $(CYAN)make k8s-tools$(RESET)        Kubernetes development & cluster management"
	@echo "  $(CYAN)make iac-tools$(RESET)        Infrastructure as Code & Cloud Security"
	@echo "  $(CYAN)make modern-cli$(RESET)       Modern terminal & productivity tools"
	@echo "  $(CYAN)make cloud-clis$(RESET)       AWS CLI, Google Cloud SDK, Azure CLI, GitHub CLI"
	@echo "  $(CYAN)make sec-tools$(RESET)        Trivy, TFSec, Checkov, SOPS, age, Vault"
	@echo "  $(CYAN)make lang-runtimes$(RESET)    Python3, Pip, uv, Node.js, Bun, Go, Rust"
	@echo "  $(CYAN)make db-tools$(RESET)         PostgreSQL, MySQL, MariaDB, Redis, MongoDB"
	@echo "  $(CYAN)make monitoring$(RESET)       Prometheus, Grafana, Thanos"
	@echo "  $(CYAN)make web-servers$(RESET)      Nginx, Apache"
	@echo "  $(CYAN)make shell-power$(RESET)      Zsh + Oh My Zsh + Starship + Nerd Fonts"
	@echo ""
	@echo "$(BOLD)$(YELLOW)🔍 TOOL CHECKING$(RESET)"
	@echo "  $(CYAN)make check-<tool>$(RESET)     Check if a specific tool is installed (e.g., make check-docker)"
	@echo "  $(CYAN)make <TOOL_NAME>$(RESET)      Uppercase tool check (e.g., make DOCKER, make KUBECTL)"
	@echo ""
	@echo "$(BOLD)$(YELLOW)🔧 INDIVIDUAL TOOLS$(RESET)"
	@echo "  Run $(CYAN)make list$(RESET) to view all 70+ individually installable tools."
	@echo ""

status:
	@$(STATUS)

check: status

list:
	@echo "$(BOLD)$(CYAN)Available Individual Tool Targets:$(RESET)"
	@echo "  • $(YELLOW)Containers & K8s:$(RESET) docker, kubectl, helm, kind, minikube, k9s, kubectx, stern, argocd, lazydocker, dive, kubeadm"
	@echo "  • $(YELLOW)Cloud & IaC:$(RESET)      awscli, gcloud, azure, eksctl, terraform, opentofu, terragrunt, tflint, tfsec, ansible"
	@echo "  • $(YELLOW)Security:$(RESET)         trivy, checkov, sops, age, vault"
	@echo "  • $(YELLOW)Modern CLI:$(RESET)       fzf, ripgrep, bat, eza, zoxide, lazygit, gh, jq, yq, starship"
	@echo "  • $(YELLOW)Languages:$(RESET)        python3, pip, uv, node, npm, bun, go, rust, java, nvm"
	@echo "  • $(YELLOW)Observability:$(RESET)    prometheus, grafana, thanos, sonarqube, jenkins, codeclimate"
	@echo "  • $(YELLOW)Databases:$(RESET)        postgres, mysql, mariadb, redis, mongodb, mongodb-compass"
	@echo "  • $(YELLOW)Web & Desktop:$(RESET)    nginx, apache, flameshot, gparted, chrome, brave, firefox"
	@echo "  • $(YELLOW)Shell & Power:$(RESET)    zsh, zsh-themes, powerlevel10k, spaceship, agnoster, fonts"

# ==============================================================================
# 🚀 Group Bundle Targets
# ==============================================================================

.PHONY: devops-core k8s-tools iac-tools modern-cli cloud-clis sec-tools lang-runtimes db-tools monitoring web-servers shell-power install_all

devops-core:
	@$(INSTALLER) devops-core

k8s-tools:
	@$(INSTALLER) k8s-tools

iac-tools:
	@$(INSTALLER) iac-tools

modern-cli:
	@$(INSTALLER) modern-cli

cloud-clis:
	@echo "$(CYAN)Installing Cloud CLIs (AWS, Google Cloud, Azure, GitHub)...$(RESET)"
	@$(INSTALLER) awscli
	@$(INSTALLER) gcloud
	@$(INSTALLER) azure
	@$(INSTALLER) gh

sec-tools:
	@echo "$(CYAN)Installing Security Suite (Trivy, Checkov, TFSec, SOPS, age, Vault)...$(RESET)"
	@$(INSTALLER) trivy
	@$(INSTALLER) checkov
	@$(INSTALLER) tfsec
	@$(INSTALLER) sops
	@$(INSTALLER) age
	@$(INSTALLER) vault

lang-runtimes:
	@echo "$(CYAN)Installing Modern Language Runtimes (Python, uv, Node, Bun, Go, Rust)...$(RESET)"
	@$(INSTALLER) python3
	@$(INSTALLER) pip
	@$(INSTALLER) uv
	@$(INSTALLER) node
	@$(INSTALLER) bun
	@$(INSTALLER) go
	@$(INSTALLER) rust

db-tools:
	@echo "$(CYAN)Installing Databases & Caching...$(RESET)"
	@$(INSTALLER) postgres
	@$(INSTALLER) mysql
	@$(INSTALLER) mariadb
	@$(INSTALLER) redis

monitoring:
	@echo "$(CYAN)Installing Observability & Monitoring (Prometheus, Grafana, Thanos)...$(RESET)"
	@$(INSTALLER) prometheus
	@$(INSTALLER) grafana
	@$(INSTALLER) thanos

web-servers:
	@echo "$(CYAN)Installing Web Servers (Nginx, Apache)...$(RESET)"
	@$(INSTALLER) nginx
	@$(INSTALLER) apache

shell-power:
	@echo "$(CYAN)Installing Shell & Terminal Enhancements...$(RESET)"
	@$(INSTALLER) zsh
	@$(INSTALLER) starship
	@$(INSTALLER) fzf
	@$(MAKE) fonts

install_all:
	@$(INSTALLER) install_all

# ==============================================================================
# 🐳 Containers & Kubernetes
# ==============================================================================

.PHONY: docker kubectl helm kind minikube k9s kubectx kubens stern argocd lazydocker dive kubeadm

docker:
	@$(INSTALLER) docker

kubectl:
	@$(INSTALLER) kubectl

helm:
	@$(INSTALLER) helm

kind:
	@$(INSTALLER) kind

minikube:
	@$(INSTALLER) minikube

k9s:
	@$(INSTALLER) k9s

kubectx:
	@$(INSTALLER) kubectx

kubens:
	@$(INSTALLER) kubectx

stern:
	@$(INSTALLER) stern

argocd:
	@$(INSTALLER) argocd

lazydocker:
	@$(INSTALLER) lazydocker

dive:
	@$(INSTALLER) dive

kubeadm:
	@echo "$(YELLOW)Installing kubeadm...$(RESET)"
	@$(INSTALLER) kubectl
	@if [ "$$PKG_MGR" = "apt" ]; then \
		sudo apt-get update && sudo apt-get install -y kubeadm; \
	elif [ "$$PKG_MGR" = "pacman" ]; then \
		sudo pacman -Sy --noconfirm --needed kubeadm; \
	fi

# ==============================================================================
# ☁️ Cloud, IaC & Automation
# ==============================================================================

.PHONY: aws awscli eksctl gcloud azure az terraform opentofu tofu terragrunt tflint tfsec ansible chef puppet tfenv

aws: awscli
awscli:
	@$(INSTALLER) awscli

eksctl:
	@$(INSTALLER) eksctl

gcloud:
	@$(INSTALLER) gcloud

azure: az
az:
	@$(INSTALLER) azure

terraform:
	@$(INSTALLER) terraform

opentofu: tofu
tofu:
	@$(INSTALLER) opentofu

terragrunt:
	@$(INSTALLER) terragrunt

tflint:
	@$(INSTALLER) tflint

tfsec:
	@$(INSTALLER) tfsec

ansible:
	@$(INSTALLER) ansible

tfenv:
	@if ! command -v tfenv &>/dev/null; then \
		echo "$(YELLOW)Installing tfenv...$(RESET)"; \
		git clone --depth=1 https://github.com/tfutils/tfenv.git ~/.tfenv; \
		sudo ln -sf ~/.tfenv/bin/* /usr/local/bin/ || true; \
		echo "$(GREEN)tfenv installed successfully.$(RESET)"; \
	else \
		echo "$(GREEN)tfenv is already installed.$(RESET)"; \
	fi

chef:
	@curl -L https://omnitruck.chef.io/install.sh | sudo bash

puppet:
	@$(INSTALLER) puppet

# ==============================================================================
# 🔒 Cloud Security & Secrets
# ==============================================================================

.PHONY: trivy checkov sops age vault

trivy:
	@$(INSTALLER) trivy

checkov:
	@$(INSTALLER) checkov

sops:
	@$(INSTALLER) sops

age:
	@$(INSTALLER) age

vault:
	@$(INSTALLER) vault

# ==============================================================================
# ⚡ Modern Developer CLI
# ==============================================================================

.PHONY: fzf ripgrep rg bat eza zoxide lazygit gh jq yq starship

fzf:
	@$(INSTALLER) fzf

ripgrep: rg
rg:
	@$(INSTALLER) ripgrep

bat:
	@$(INSTALLER) bat

eza:
	@$(INSTALLER) eza

zoxide:
	@$(INSTALLER) zoxide

lazygit:
	@$(INSTALLER) lazygit

gh:
	@$(INSTALLER) gh

jq:
	@$(INSTALLER) jq

yq:
	@$(INSTALLER) yq

starship:
	@$(INSTALLER) starship

# ==============================================================================
# 🐍 Runtimes, Languages & Package Managers
# ==============================================================================

.PHONY: python3 python pip uv node npm bun go golang rust cargo java nvm

python: python3
python3:
	@$(INSTALLER) python3

pip:
	@$(INSTALLER) pip

uv:
	@$(INSTALLER) uv

node:
	@$(INSTALLER) node

npm:
	@$(INSTALLER) npm

bun:
	@$(INSTALLER) bun

go: golang
golang:
	@$(INSTALLER) go

rust: cargo
cargo:
	@$(INSTALLER) rust

java:
	@$(INSTALLER) java

nvm:
	@if [ ! -d "$$HOME/.nvm" ]; then \
		echo "$(YELLOW)Installing NVM...$(RESET)"; \
		curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash; \
		echo "$(GREEN)NVM installed! Run: export NVM_DIR=\"\$$HOME/.nvm\" && [ -s \"\$$NVM_DIR/nvm.sh\" ] && \. \"\$$NVM_DIR/nvm.sh\"$(RESET)"; \
	else \
		echo "$(GREEN)NVM is already installed.$(RESET)"; \
	fi

# ==============================================================================
# 📊 Monitoring, CI/CD & Observability
# ==============================================================================

.PHONY: prometheus grafana thanos sonarqube jenkins codeclimate glasscube

prometheus:
	@$(INSTALLER) prometheus

grafana:
	@$(INSTALLER) grafana

thanos:
	@$(INSTALLER) thanos

sonarqube:
	@echo "$(YELLOW)Installing SonarQube Scanner CLI...$(RESET)"
	@curl -s https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-5.0.1.3006-linux.zip -o /tmp/sonar.zip || true
	@if [ -f /tmp/sonar.zip ]; then \
		unzip -q -o /tmp/sonar.zip -d /tmp/; \
		sudo mv /tmp/sonar-scanner-* /opt/sonar-scanner || true; \
		sudo ln -sf /opt/sonar-scanner/bin/sonar-scanner /usr/local/bin/sonar-scanner || true; \
		rm -f /tmp/sonar.zip; \
		echo "$(GREEN)SonarQube Scanner installed successfully.$(RESET)"; \
	fi

jenkins:
	@echo "$(YELLOW)Installing Jenkins...$(RESET)"
	@$(INSTALLER) java
	@if [ "$$PKG_MGR" = "apt" ]; then \
		curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee /usr/share/keyrings/jenkins-keyring.asc > /dev/null; \
		echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/ | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null; \
		sudo apt-get update && sudo apt-get install -y jenkins; \
		sudo systemctl enable --now jenkins || true; \
	else \
		echo "$(YELLOW)For Jenkins, Docker or Kubernetes deployment is recommended: docker run -p 8080:8080 -p 50000:50000 jenkins/jenkins:lts$(RESET)"; \
	fi

codeclimate:
	@curl -L https://github.com/codeclimate/codeclimate/archive/master.tar.gz | tar xvz && \
		cd codeclimate-master && sudo make install && cd .. && rm -rf codeclimate-master

glasscube:
	@curl -fsSL https://raw.githubusercontent.com/glasscube/glasscube/main/install.sh | sudo bash

# ==============================================================================
# 💾 Databases & Web Servers
# ==============================================================================

.PHONY: postgres postgresql mysql mariadb redis mongodb mongodb-compass nginx apache

postgres: postgresql
postgresql:
	@$(INSTALLER) postgres

mysql:
	@$(INSTALLER) mysql

mariadb:
	@$(INSTALLER) mariadb

redis:
	@$(INSTALLER) redis

mongodb:
	@echo "$(YELLOW)Installing MongoDB...$(RESET)"
	@if [ "$$PKG_MGR" = "brew" ]; then \
		brew tap mongodb/brew && brew install mongodb-community; \
	elif [ "$$PKG_MGR" = "pacman" ]; then \
		sudo pacman -Sy --noconfirm --needed mongodb-bin || sudo pacman -Sy --noconfirm --needed mongodb; \
	else \
		$(INSTALLER) docker; \
		echo "$(GREEN)Tip: Run MongoDB via Docker: docker run -d -p 27017:27017 --name mongodb mongo$(RESET)"; \
	fi

mongodb-compass:
	@echo "$(YELLOW)MongoDB Compass download: https://www.mongodb.com/products/compass$(RESET)"

nginx:
	@$(INSTALLER) nginx

apache:
	@$(INSTALLER) apache

# ==============================================================================
# 🧰 General System Utilities & Desktop
# ==============================================================================

.PHONY: git vim curl wget unzip htop tmux tree flameshot gparted chrome brave firefox ubuntu-basics

git:
	@$(INSTALLER) git

vim:
	@$(INSTALLER) vim

curl:
	@$(INSTALLER) curl

wget:
	@$(INSTALLER) wget

unzip:
	@$(INSTALLER) unzip

htop:
	@$(INSTALLER) htop

tmux:
	@$(INSTALLER) tmux

tree:
	@$(INSTALLER) tree

flameshot:
	@$(INSTALLER) flameshot

gparted:
	@$(INSTALLER) gparted

chrome:
	@$(INSTALLER) chrome

brave:
	@$(INSTALLER) brave

firefox:
	@$(INSTALLER) firefox

ubuntu-basics:
	@$(MAKE) git vim curl wget unzip htop tmux tree

# ==============================================================================
# 🐚 Shell & Oh-My-Zsh Themes
# ==============================================================================

.PHONY: zsh zsh-themes powerlevel10k spaceship agnoster fonts

zsh:
	@$(INSTALLER) zsh

zsh-themes: powerlevel10k spaceship agnoster fonts

powerlevel10k:
	@if [ ! -d "$${ZSH_CUSTOM:-$$HOME/.oh-my-zsh/custom}/themes/powerlevel10k" ]; then \
		echo "$(YELLOW)Installing Powerlevel10k...$(RESET)"; \
		git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$${ZSH_CUSTOM:-$$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"; \
		echo "$(GREEN)Powerlevel10k installed! Set ZSH_THEME=\"powerlevel10k/powerlevel10k\" in ~/.zshrc$(RESET)"; \
	else \
		echo "$(GREEN)Powerlevel10k is already installed.$(RESET)"; \
	fi

spaceship:
	@if [ ! -d "$${ZSH_CUSTOM:-$$HOME/.oh-my-zsh/custom}/themes/spaceship-prompt" ]; then \
		echo "$(YELLOW)Installing Spaceship Prompt...$(RESET)"; \
		git clone --depth=1 https://github.com/spaceship-prompt/spaceship-prompt.git "$${ZSH_CUSTOM:-$$HOME/.oh-my-zsh/custom}/themes/spaceship-prompt"; \
		ln -sf "$${ZSH_CUSTOM:-$$HOME/.oh-my-zsh/custom}/themes/spaceship-prompt/spaceship.zsh-theme" "$${ZSH_CUSTOM:-$$HOME/.oh-my-zsh/custom}/themes/spaceship.zsh-theme"; \
		echo "$(GREEN)Spaceship theme installed! Set ZSH_THEME=\"spaceship\" in ~/.zshrc$(RESET)"; \
	else \
		echo "$(GREEN)Spaceship is already installed.$(RESET)"; \
	fi

agnoster:
	@if [ ! -f "$${ZSH_CUSTOM:-$$HOME/.oh-my-zsh/custom}/themes/agnoster.zsh-theme" ]; then \
		echo "$(YELLOW)Installing Agnoster theme...$(RESET)"; \
		mkdir -p "$${ZSH_CUSTOM:-$$HOME/.oh-my-zsh/custom}/themes"; \
		curl -fsSL https://raw.githubusercontent.com/agnoster/agnoster-zsh-theme/master/agnoster.zsh-theme -o "$${ZSH_CUSTOM:-$$HOME/.oh-my-zsh/custom}/themes/agnoster.zsh-theme"; \
		echo "$(GREEN)Agnoster theme installed! Set ZSH_THEME=\"agnoster\" in ~/.zshrc$(RESET)"; \
	else \
		echo "$(GREEN)Agnoster is already installed.$(RESET)"; \
	fi

fonts:
	@echo "$(YELLOW)Installing Powerline and Nerd Fonts...$(RESET)"
	@mkdir -p "$$HOME/.local/share/fonts"
	@curl -fLo "$$HOME/.local/share/fonts/FiraCode-Regular.ttf" \
		https://github.com/ryanoasis/nerd-fonts/raw/master/patched-fonts/FiraCode/Regular/FiraCodeNerdFont-Regular.ttf 2>/dev/null || true
	@if command -v fc-cache &>/dev/null; then fc-cache -f "$$HOME/.local/share/fonts" 2>/dev/null || true; fi
	@echo "$(GREEN)Font installation complete.$(RESET)"

# ==============================================================================
# 🔍 Individual Check & Uppercase Targets (Fulfills make <TOOL_NAME>)
# ==============================================================================

check-%:
	@$(INSTALLER) check $*

# Uppercase check aliases
DOCKER: check-docker
KUBECTL: check-kubectl
HELM: check-helm
KIND: check-kind
MINIKUBE: check-minikube
K9S: check-k9s
KUBECTX: check-kubectx
TERRAFORM: check-terraform
OPENTOFU: check-tofu
TOFU: check-tofu
TERRAGRUNT: check-terragrunt
TFLINT: check-tflint
TFSEC: check-tfsec
TRIVY: check-trivy
CHECKOV: check-checkov
ANSIBLE: check-ansible
AWS: check-aws
AWSCLI: check-aws
GCLOUD: check-gcloud
AZURE: check-az
FZF: check-fzf
RIPGREP: check-rg
RG: check-rg
BAT: check-bat
EZA: check-eza
ZOXIDE: check-zoxide
LAZYGIT: check-lazygit
LAZYDOCKER: check-lazydocker
GH: check-gh
JQ: check-jq
YQ: check-yq
STARSHIP: check-starship
SOPS: check-sops
VAULT: check-vault
PYTHON: check-python3
PYTHON3: check-python3
PIP: check-pip
UV: check-uv
NODE: check-node
NPM: check-npm
BUN: check-bun
GO: check-go
RUST: check-rustc
JAVA: check-java
PROMETHEUS: check-prometheus
GRAFANA: check-grafana-server
POSTGRES: check-psql
MYSQL: check-mysql
MARIADB: check-mariadb
REDIS: check-redis-server
NGINX: check-nginx
APACHE: check-apache2
ZSH: check-zsh
GIT: check-git
VIM: check-vim
TMUX: check-tmux
HTOP: check-htop
FLAMESHOT: check-flameshot
GPARTED: check-gparted
