#!/usr/bin/env sh
# AIBTC Skills Installer
# Usage: curl -fsSL aibtc.com/install | sh

set -e

REPO_URL="https://github.com/xyzerobtc/BitflowFinance-bff-skills"
REPO_DIR="BitflowFinance-bff-skills"
PYTHON_MIN="3.13"

# Colors (if terminal supports it)
if [ -t 1 ]; then
  BOLD="\033[1m"
  GREEN="\033[0;32m"
  YELLOW="\033[0;33m"
  RED="\033[0;31m"
  RESET="\033[0m"
else
  BOLD=""
  GREEN=""
  YELLOW=""
  RED=""
  RESET=""
fi

print_header() {
  printf "\n${BOLD}%s${RESET}\n" "$1"
}

print_ok() {
  printf "  ${GREEN}✓${RESET} %s\n" "$1"
}

print_warn() {
  printf "  ${YELLOW}!${RESET} %s\n" "$1"
}

print_err() {
  printf "  ${RED}✗${RESET} %s\n" "$1"
}

# ── Banner ────────────────────────────────────────────────────────────────────
printf "\n${BOLD}AIBTC Skills Installer${RESET}\n"
printf "Skills Pay The Bills — Build AIBTC Skills, Get Paid in BTC.\n"
printf "%s\n" "────────────────────────────────────────────────────────"

# ── OS detection ──────────────────────────────────────────────────────────────
OS="$(uname -s)"
case "$OS" in
  Linux*)  OS_TYPE="linux" ;;
  Darwin*) OS_TYPE="macos" ;;
  *)
    print_err "Unsupported OS: $OS"
    exit 1
    ;;
esac
print_ok "Detected OS: $OS_TYPE"

# ── Check: git ────────────────────────────────────────────────────────────────
print_header "Checking dependencies..."

if ! command -v git >/dev/null 2>&1; then
  print_err "git is not installed. Please install git and re-run this script."
  exit 1
fi
print_ok "git $(git --version | awk '{print $3}')"

# ── Install: uv (Python package manager) ─────────────────────────────────────
if command -v uv >/dev/null 2>&1; then
  print_ok "uv $(uv --version 2>&1 | awk '{print $2}')"
else
  print_warn "uv not found — installing..."
  curl -LsSf https://astral.sh/uv/install.sh | sh
  # Add uv to PATH for the remainder of this script
  export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$PATH"
  if command -v uv >/dev/null 2>&1; then
    print_ok "uv installed"
  else
    print_err "uv installation failed. See https://docs.astral.sh/uv/"
    exit 1
  fi
fi

# ── Check: Python 3.13+ (managed by uv) ──────────────────────────────────────
if command -v uv >/dev/null 2>&1; then
  PYTHON_VERSION="$(uv python find "$PYTHON_MIN" 2>/dev/null | head -1 || true)"
  if [ -z "$PYTHON_VERSION" ]; then
    print_warn "Python $PYTHON_MIN not found — installing via uv..."
    uv python install "$PYTHON_MIN"
    print_ok "Python $PYTHON_MIN installed"
  else
    print_ok "Python $PYTHON_MIN available"
  fi
fi

# ── Install: bun ──────────────────────────────────────────────────────────────
if command -v bun >/dev/null 2>&1; then
  print_ok "bun $(bun --version)"
else
  print_warn "bun not found — installing..."
  curl -fsSL https://bun.sh/install | sh
  export PATH="$HOME/.bun/bin:$PATH"
  if command -v bun >/dev/null 2>&1; then
    print_ok "bun installed"
  else
    print_err "bun installation failed. See https://bun.sh"
    exit 1
  fi
fi

# ── Clone repository ──────────────────────────────────────────────────────────
print_header "Setting up AIBTC Skills repository..."

if [ -d "$REPO_DIR" ]; then
  print_warn "Directory '$REPO_DIR' already exists — pulling latest changes..."
  git -C "$REPO_DIR" pull --ff-only
else
  git clone "$REPO_URL" "$REPO_DIR"
  print_ok "Repository cloned"
fi

cd "$REPO_DIR"

# ── Python environment setup (if pyproject.toml/requirements exist) ───────────
if [ -f "pyproject.toml" ] || [ -f "requirements.txt" ]; then
  print_header "Installing Python dependencies..."
  uv sync
  print_ok "Python dependencies installed"
fi

# ── TypeScript / Bun setup ────────────────────────────────────────────────────
if [ -f "package.json" ]; then
  print_header "Installing TypeScript dependencies..."
  bun install
  print_ok "TypeScript dependencies installed"
fi

# ── Environment configuration ─────────────────────────────────────────────────
if [ -f ".env.example" ] && [ ! -f ".env" ]; then
  cp .env.example .env
  print_warn "Copied .env.example → .env  (edit this file with your settings)"
fi

# ── Done ──────────────────────────────────────────────────────────────────────
printf "\n%s\n" "────────────────────────────────────────────────────────"
printf "${BOLD}${GREEN}AIBTC Skills environment ready!${RESET}\n\n"
printf "  Next steps:\n"
printf "    cd %s\n" "$REPO_DIR"
printf "    cp .env.example .env   # (if not done yet)\n"
printf "    # Build your skill and submit it for BTC rewards\n\n"
printf "  Docs:  https://aibtc.com/docs\n"
printf "  Repo:  %s\n\n" "$REPO_URL"
