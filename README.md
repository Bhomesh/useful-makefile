<div align="center">

# 🛠️ Universal DevOps & Developer Environment Toolkit

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platforms](https://img.shields.io/badge/Platform-Linux%20%7C%20macOS%20%7C%20WSL-blue.svg)](https://github.com/Bhomesh/useful-makefile)
[![Arch](https://img.shields.io/badge/Arch-x86__64%20%7C%20ARM64-success.svg)](https://github.com/Bhomesh/useful-makefile)
[![Made with Make](https://img.shields.io/badge/Made%20with-GNU%20Make-1f425f.svg)](https://www.gnu.org/software/make/)
[![Bash](https://img.shields.io/badge/Shell-Bash-4EAA25.svg)](https://www.gnu.org/software/bash/)
[![CI](https://github.com/Bhomesh/useful-makefile/actions/workflows/ci.yml/badge.svg)](https://github.com/Bhomesh/useful-makefile/actions/workflows/ci.yml)

**A high-performance, multi-platform Makefile toolkit to provision, audit, and manage over 70+ modern DevOps, Kubernetes, Cloud, Security, and CLI developer tools across Linux, macOS, and WSL.**

[Quick Start](#-quick-start) •
[Platform Matrix](#-multi-platform-matrix) •
[Suite Bundles](#-suite-bundles) •
[Full Tool Directory](#-available-tools--categories) •
[Tool Audit](#-tool-status--audit) •
[Contributing](#-contributing)

</div>

---

## ⚡ What Makes This Toolkit Special?

- 🚀 **Blazingly Fast**: Zero sluggish parse-time checks. Target discovery runs in `< 0.05s`.
- 🌍 **True Multi-Platform Support**: Auto-detects OS (`Linux`, `macOS / Darwin`, `WSL`) and CPU architecture (`x86_64 / amd64`, `aarch64 / arm64` including Apple Silicon M-series & AWS Graviton).
- 📦 **Multi-Package Manager**: Dynamically coordinates with `apt`, `brew` (Homebrew), `pacman`, `dnf`, `zypper`, and `apk`, falling back to official architecture-tailored binary releases.
- 🎯 **70+ Curated Tools**: Cloud CLIs, Kubernetes management, Infrastructure as Code, Security scanners, Modern terminal CLI replacements, and Language runtimes.
- 📊 **Instant Status Auditing**: Run `make status` to inspect all tools, installation states, and versions across your system in a clean, aligned table.
- 🔁 **Idempotent & Safe**: Every tool check validates whether it is already present before attempting an installation, preventing broken dependencies and duplicate packages.

---

## 🖥️ Multi-Platform Matrix

| Operating System | Package Manager / Installation Mode | Architectures Supported |
| :--- | :--- | :--- |
| **Ubuntu / Debian / Pop!_OS / Mint** | `apt-get` / `apt` + Keyrings + Official Binaries | `x86_64` (amd64), `aarch64` (arm64) |
| **Arch Linux / Manjaro / EndeavourOS**| `pacman` + Native Arch Repos + Official Binaries | `x86_64` (amd64), `aarch64` (arm64) |
| **Fedora / RHEL / CentOS / Rocky** | `dnf` / `yum` + Official RPMs & Binaries | `x86_64` (amd64), `aarch64` (arm64) |
| **openSUSE / SLES** | `zypper` + Official Binaries | `x86_64` (amd64), `aarch64` (arm64) |
| **Alpine Linux** | `apk` + Static Binaries | `x86_64` (amd64), `aarch64` (arm64) |
| **macOS (Darwin)** | `brew` (Homebrew) + Standalone Binaries | Intel (`x86_64`), Apple Silicon (`arm64`) |
| **Windows WSL / WSL2** | Supported seamlessly via underlying Linux distribution | `x86_64` (amd64), `aarch64` (arm64) |

---

## 🚀 Quick Start

```bash
# 1. Clone this repository
git clone https://github.com/Bhomesh/useful-makefile.git
cd useful-makefile

# 2. View interactive help and quickstart targets
make help

# 3. Check what tools are already installed on your system
make status

# 4. Install a curated suite (e.g. Core DevOps tools)
make devops-core

# 5. Or install specific individual tools
make k9s
make terraform
make zoxide
```

---

## 📦 Suite Bundles

Instead of installing dozens of tools one by one, use convenient curated bundles:

| Target | Description | Included Tools |
| :--- | :--- | :--- |
| `make devops-core` | Core essentials for day-to-day DevOps work | Docker, kubectl, Helm, Terraform, AWS CLI, k9s, kubectx |
| `make k8s-tools` | Complete Kubernetes development and administration | kubectl, Helm, Kind, Minikube, k9s, kubectx, Stern, ArgoCD |
| `make iac-tools` | Infrastructure as Code, linting, and cloud compliance | Terraform, OpenTofu, Terragrunt, TFLint, TFSec, Trivy, Checkov, Ansible, SOPS, age |
| `make modern-cli` | Next-generation terminal productivity utilities | fzf, ripgrep, bat, eza, zoxide, lazygit, lazydocker, gh, jq, yq, starship |
| `make cloud-clis` | Major public cloud & git forge CLI tools | AWS CLI, Google Cloud SDK, Azure CLI, GitHub CLI |
| `make sec-tools` | Cloud security, vulnerability scanners & secret encryption | Trivy, Checkov, TFSec, SOPS, age, HashiCorp Vault |
| `make lang-runtimes` | Modern development languages & next-gen package managers | Python 3, Pip, uv, Node.js, Bun, Go, Rust / Cargo |
| `make db-tools` | Essential relational, NoSQL, and in-memory databases | PostgreSQL, MySQL, MariaDB, Redis |
| `make monitoring` | Metrics collection and dashboard visualization | Prometheus, Grafana, Thanos |
| `make web-servers` | Battle-tested HTTP and reverse-proxy servers | Nginx, Apache |
| `make shell-power` | Supercharge your terminal experience | Zsh, Oh My Zsh, Starship prompt, fzf, Nerd Fonts |
| `make install_all` | Automated installation of all primary development suites | All core suites installed in order |

---

## 🧰 Available Tools & Categories

### 🐳 Containers & Kubernetes
| Command | Tool | Description |
| :--- | :--- | :--- |
| `make docker` | **Docker** | Containerization engine and CLI |
| `make kubectl` | **kubectl** | Kubernetes command-line cluster controller |
| `make helm` | **Helm** | Kubernetes package manager |
| `make k9s` | **k9s** | Fast terminal UI for Kubernetes cluster navigation |
| `make kubectx` | **kubectx & kubens** | Instant Kubernetes context & namespace switcher |
| `make kind` | **Kind** | Run local Kubernetes clusters using Docker containers |
| `make minikube` | **Minikube** | Local single-node Kubernetes cluster emulator |
| `make argocd` | **ArgoCD CLI** | GitOps continuous delivery controller CLI |
| `make stern` | **Stern** | Multi-pod and multi-container log tailing |
| `make lazydocker`| **lazydocker** | Simple terminal UI for both Docker and Docker Compose |
| `make dive` | **dive** | Tool for exploring docker image layer contents and wasting size |
| `make kubeadm` | **kubeadm** | Kubernetes cluster bootstrapping tool |

### ☁️ Cloud & Infrastructure as Code (IaC)
| Command | Tool | Description |
| :--- | :--- | :--- |
| `make terraform` | **Terraform** | HashiCorp declarative infrastructure provisioning |
| `make opentofu` | **OpenTofu** | Open-source community fork of Terraform |
| `make terragrunt`| **Terragrunt** | Thin wrapper providing DRY configurations for Terraform |
| `make ansible` | **Ansible** | Agentless IT automation and configuration management |
| `make awscli` | **AWS CLI** | Official Amazon Web Services management interface |
| `make eksctl` | **eksctl** | Official CLI tool for Amazon EKS |
| `make gcloud` | **Google Cloud SDK** | Tools and libraries for Google Cloud Platform |
| `make azure` | **Azure CLI** | Cross-platform command-line tool for Microsoft Azure |
| `make tflint` | **TFLint** | Pluggable Terraform linter |
| `make tfenv` | **tfenv** | Terraform version manager |
| `make chef` | **Chef** | Infrastructure automation client |
| `make puppet` | **Puppet Agent** | Configuration management agent |

### 🔒 Security, Compliance & Secrets
| Command | Tool | Description |
| :--- | :--- | :--- |
| `make trivy` | **Trivy** | Comprehensive vulnerability and misconfiguration scanner |
| `make checkov` | **Checkov** | Static code analysis tool for infrastructure as code security |
| `make tfsec` | **TFSec** | Security scanner for Terraform code |
| `make sops` | **Mozilla SOPS** | Editor for encrypted files (AWS KMS, GCP KMS, Azure KV, age) |
| `make age` | **age** | Simple, modern, and secure file encryption tool |
| `make vault` | **Vault** | HashiCorp Vault secrets management CLI |

### ⚡ Modern CLI & Productivity Tools
| Command | Tool | Description |
| :--- | :--- | :--- |
| `make fzf` | **fzf** | Command-line fuzzy interactive finder |
| `make ripgrep` | **ripgrep (`rg`)** | Ultrafast line-oriented search tool |
| `make bat` | **bat** | Cat clone with syntax highlighting and Git integration |
| `make eza` | **eza** | Modern, maintained replacement for `ls` |
| `make zoxide` | **zoxide** | Smarter `cd` command tracking frequent directories |
| `make lazygit` | **lazygit** | Simple terminal UI for git commands |
| `make gh` | **GitHub CLI** | GitHub pull requests, issues, and workflow dispatcher |
| `make jq` | **jq** | Lightweight and flexible command-line JSON processor |
| `make yq` | **yq** | Portable command-line YAML and XML processor |
| `make starship` | **Starship** | Fast, customizable cross-shell prompt |

### 🐍 Languages, Runtimes & Package Managers
| Command | Tool | Description |
| :--- | :--- | :--- |
| `make python3` | **Python 3** | Python programming language |
| `make pip` | **Pip** | Python package installer |
| `make uv` | **uv** | Blazingly fast Python package manager and resolver |
| `make node` | **Node.js** | JavaScript runtime built on Chrome's V8 engine |
| `make npm` | **NPM** | Default package manager for Node.js |
| `make bun` | **Bun** | Fast all-in-one JavaScript runtime, bundler & package manager |
| `make nvm` | **NVM** | Node Version Manager |
| `make go` | **Go** | Golang compiler and toolchain |
| `make rust` | **Rust & Cargo** | Rust programming language and package manager via rustup |
| `make java` | **Java OpenJDK** | Java Development Kit (JDK) & Runtime (JRE) |

### 📊 Observability, CI/CD & Code Quality
| Command | Tool | Description |
| :--- | :--- | :--- |
| `make prometheus` | **Prometheus** | Systems monitoring and time-series database |
| `make grafana` | **Grafana** | Operational dashboards and metrics visualization |
| `make thanos` | **Thanos** | Highly available Prometheus setup with long-term storage |
| `make sonarqube` | **SonarQube Scanner** | Code quality and static code inspection CLI |
| `make jenkins` | **Jenkins** | Automation server for building, testing, and deploying |
| `make codeclimate`| **CodeClimate** | Quality analysis engine CLI |
| `make glasscube` | **Glasscube** | Cloud observability engine |

### 💾 Databases & Web Servers
| Command | Tool | Description |
| :--- | :--- | :--- |
| `make postgres` | **PostgreSQL** | Powerful, open-source object-relational database system |
| `make mysql` | **MySQL Server** | Relational database management system |
| `make mariadb` | **MariaDB Server** | Open-source relational database fork of MySQL |
| `make redis` | **Redis** | In-memory key-value data structure store |
| `make mongodb` | **MongoDB** | Document-oriented NoSQL database |
| `make nginx` | **Nginx** | High-performance HTTP server and reverse proxy |
| `make apache` | **Apache HTTPD** | Robust, commercial-grade web server |

### 🐚 Shell, Themes & Desktop
| Command | Tool | Description |
| :--- | :--- | :--- |
| `make zsh` | **Zsh + Oh My Zsh**| Extended shell with auto-completions and plugins |
| `make powerlevel10k`| **Powerlevel10k** | Fast and visually rich theme for Zsh |
| `make spaceship` | **Spaceship Prompt**| Minimalistic, powerful and customizable Zsh prompt |
| `make agnoster` | **Agnoster Theme** | Clean Powerline-style Zsh theme |
| `make fonts` | **Nerd & Powerline Fonts**| Patched developer typography (FiraCode Nerd Font) |
| `make flameshot` | **Flameshot** | Powerful yet simple screenshot annotation software |
| `make gparted` | **GParted** | Partition editor for disk management |
| `make git` | **Git** | Distributed version control system |
| `make vim` | **Vim** | Highly configurable text editor |
| `make tmux` | **Tmux** | Terminal multiplexer |
| `make htop` | **Htop** | Interactive process viewer |
| `make tree` | **Tree** | Recursive directory listing visualizer |

---

## 🔍 Tool Status & Audit

### Auditing All Tools
Run the built-in system auditor to inspect which tools are present and their exact versions:

```bash
make status
```

**Sample Output:**
```text
======================================================================================
                      🛠️  Useful-Makefile: Tool Status Audit                          
======================================================================================
  CATEGORY               | TOOL             | STATUS     | VERSION / DETAILS                            
  -----------------------+------------------+------------+---------------------------------------------
  🐳 Container           | Docker           | INSTALLED  | Docker version 28.0.1, build 068a01e         
  🚢 Kubernetes          | kubectl          | INSTALLED  | Client Version: v1.37.1                      
  🚢 Kubernetes          | Helm             | NOT FOUND  | -                                            
  🚢 Kubernetes          | k9s (TUI)        | INSTALLED  | Version 0.51.0                               
  🏗️  IaC                | Terraform        | INSTALLED  | Terraform v1.11.0                            
  ⚡ Modern CLI           | bat              | INSTALLED  | bat 0.25.0                                   
  ⚡ Modern CLI           | GitHub CLI       | INSTALLED  | gh version 2.67.0                            
  🐍 Runtime             | Python 3         | INSTALLED  | Python 3.13.2                                
======================================================================================
```

### Checking Individual Tools
Check the status and version of any individual tool by using `make check-<tool>` or by typing the tool in uppercase:

```bash
# Check Docker
make DOCKER
# or
make check-docker

# Check kubectl
make KUBECTL
# or
make check-kubectl

# Check Terraform
make TERRAFORM
```

---

## 🌐 Default Access URLs & Ports

When services are launched locally:

| Service | Default URL | Default Credentials |
| :--- | :--- | :--- |
| **Prometheus** | `http://localhost:9090` | N/A |
| **Grafana** | `http://localhost:3000` | `admin` / `admin` |
| **Jenkins** | `http://localhost:8080` | Generated during setup (`/var/lib/jenkins/secrets/initialAdminPassword`) |
| **SonarQube** | `http://localhost:9000` | `admin` / `admin` |
| **MySQL / MariaDB** | `localhost:3306` | Root / prompt |
| **PostgreSQL** | `localhost:5432` | `postgres` |
| **Redis** | `localhost:6379` | Default passwordless |
| **MongoDB** | `localhost:27017` | Default passwordless |
| **Nginx / Apache** | `http://localhost:80` | N/A |

---

## 🤝 Contributing

Contributions, bug reports, and new tool requests are always welcome!

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/AddAwesomeTool`)
3. **Commit** your changes (`git commit -m 'feat: add awesome-tool installer'`)
4. **Push** to the branch (`git push origin feature/AddAwesomeTool`)
5. **Open** a Pull Request

---

## 📝 License

Distributed under the **MIT License**. See [LICENSE](LICENSE) for more details.

---

<div align="center">

Crafted with ❤️ by [Bhomesh](https://github.com/bhomesh)

⭐ Star this repository if it helps streamline your DevOps workflow!

</div>
