# Contributing to Useful-Makefile

Thank you for your interest in contributing to **Useful-Makefile**! We appreciate all contributions, whether it's adding new developer tools, fixing edge cases across platforms, or improving documentation.

---

## 🧭 Code of Conduct

Please review and adhere to our [Code of Conduct](CODE_OF_CONDUCT.md) in all interactions within this project.

---

## 🛠️ How to Contribute

### 1. Adding a New Tool

When adding a new tool to `Makefile` and `scripts/installer.sh`:

1. **Check Multi-Platform Support**:
   - Provide support or fallbacks for:
     - Linux (`apt`, `pacman`, `dnf`, `zypper`, or direct binary release)
     - macOS (`brew` or direct binary release)
     - Architectures: `amd64` (`x86_64`) and `arm64` (`aarch64`)
2. **Make it Idempotent**:
   - Verify whether the binary is already installed before attempting installation.
3. **Register Targets**:
   - Add target in `Makefile`:
     ```makefile
     mytool:
     	@$(INSTALLER) mytool
     ```
   - Add uppercase check target in `Makefile`:
     ```makefile
     MYTOOL: check-mytool
     ```
   - Add version extraction in `get_cmd_version()` in `scripts/status.sh` and `check_tool()` in `scripts/installer.sh`.
4. **Update Documentation**:
   - Add the tool to the table in `README.md` under the appropriate category.

---

## 🧪 Local Testing & Verification

Before submitting a Pull Request, verify your changes:

```bash
# 1. Validate shell scripts syntax
bash -n scripts/installer.sh
bash -n scripts/status.sh

# 2. Test make discovery & status audit
make help
make list
make status

# 3. Test check commands
make check-git
make check-<your-tool>
```

---

## 📝 Commit Convention

We follow conventional commit guidelines:

- `feat:` New tool or capability added
- `fix:` Bug fix or path correction
- `docs:` Documentation improvements
- `refactor:` Code cleanup or architectural optimization
- `ci:` Changes to GitHub Actions or testing workflows

---

## 🚀 Submitting a Pull Request

1. Fork the repo and create your branch from `main`:
   ```bash
   git checkout -b feat/add-mytool
   ```
2. Commit your changes with meaningful commit messages.
3. Push to your fork:
   ```bash
   git push origin feat/add-mytool
   ```
4. Open a Pull Request against `main`.
