#!/usr/bin/env bash
# ==============================================================================
# Google CLI Tools - Setup Script
# ==============================================================================
# This script installs three Google CLI tools:
#   1. Google Cloud CLI (gcloud) - Google Cloud infrastructure management
#   2. Google Workspace CLI (gws) - Google Workspace APIs (Drive, Gmail, etc.)
#   3. Gemini CLI - Google Gemini AI agent in your terminal
# ==============================================================================

set -euo pipefail

echo "============================================"
echo "  Google CLI Tools - Installation Script"
echo "============================================"
echo ""

# ----------------------------
# 1. Google Cloud CLI (gcloud)
# ----------------------------
install_gcloud() {
    echo "[1/3] Installing Google Cloud CLI (gcloud)..."

    if command -v gcloud &>/dev/null; then
        echo "  gcloud is already installed: $(gcloud --version 2>&1 | head -1)"
        return 0
    fi

    # Method A: apt-based install (Debian/Ubuntu)
    if command -v apt-get &>/dev/null; then
        echo "  Trying apt-based installation..."
        apt-get update -qq
        apt-get install -y -qq apt-transport-https ca-certificates gnupg curl

        curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg \
            | gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg

        echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" \
            | tee /etc/apt/sources.list.d/google-cloud-sdk.list

        apt-get update -qq && apt-get install -y -qq google-cloud-cli
        echo "  gcloud installed successfully via apt."
        return 0
    fi

    # Method B: tar.gz download (any Linux)
    echo "  Downloading Google Cloud CLI archive..."
    local ARCH
    ARCH="$(uname -m)"
    if [[ "$ARCH" == "x86_64" ]]; then
        ARCH="x86_64"
    elif [[ "$ARCH" == "aarch64" || "$ARCH" == "arm64" ]]; then
        ARCH="arm"
    fi

    curl -fsSL "https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-linux-${ARCH}.tar.gz" \
        -o /tmp/google-cloud-cli.tar.gz

    tar -xzf /tmp/google-cloud-cli.tar.gz -C /opt/
    /opt/google-cloud-sdk/install.sh --quiet --path-update true
    ln -sf /opt/google-cloud-sdk/bin/gcloud /usr/local/bin/gcloud
    rm -f /tmp/google-cloud-cli.tar.gz

    echo "  gcloud installed successfully."
}

# ----------------------------
# 2. Google Workspace CLI (gws)
# ----------------------------
install_gws() {
    echo "[2/3] Installing Google Workspace CLI (gws)..."

    if command -v gws &>/dev/null; then
        echo "  gws is already installed: $(gws --version 2>&1 | head -1)"
        return 0
    fi

    if command -v npm &>/dev/null; then
        npm install -g @googleworkspace/cli
        echo "  gws installed successfully via npm."
    elif command -v cargo &>/dev/null; then
        echo "  Installing gws from source via cargo..."
        cargo install --git https://github.com/googleworkspace/cli
        echo "  gws installed successfully via cargo."
    else
        echo "  ERROR: npm or cargo is required to install gws."
        echo "  Install Node.js (https://nodejs.org) or Rust (https://rustup.rs) first."
        return 1
    fi
}

# ----------------------------
# 3. Gemini CLI
# ----------------------------
install_gemini() {
    echo "[3/3] Installing Gemini CLI..."

    if command -v gemini &>/dev/null; then
        echo "  Gemini CLI is already installed: $(gemini --version 2>&1 | head -1)"
        return 0
    fi

    if command -v npm &>/dev/null; then
        npm install -g @google/gemini-cli
        echo "  Gemini CLI installed successfully via npm."
    else
        echo "  ERROR: npm is required to install Gemini CLI."
        echo "  Install Node.js (https://nodejs.org) first."
        return 1
    fi
}

# ----------------------------
# Google Cloud Python Libraries
# ----------------------------
install_python_libs() {
    echo ""
    echo "[Bonus] Installing Google Cloud Python client libraries..."

    if command -v pip &>/dev/null || command -v pip3 &>/dev/null; then
        local PIP_CMD
        PIP_CMD="$(command -v pip3 || command -v pip)"
        $PIP_CMD install google-cloud-storage google-cloud-bigquery google-auth
        echo "  Google Cloud Python libraries installed."
    else
        echo "  pip not found, skipping Python libraries."
    fi
}

# ----------------------------
# Run installations
# ----------------------------
install_gcloud
echo ""
install_gws
echo ""
install_gemini
echo ""
install_python_libs

echo ""
echo "============================================"
echo "  Installation Summary"
echo "============================================"
echo ""

check_tool() {
    local name="$1"
    local cmd="$2"
    if command -v "$cmd" &>/dev/null; then
        echo "  [OK] $name: $($cmd --version 2>&1 | head -1)"
    else
        echo "  [--] $name: not found"
    fi
}

check_tool "Google Cloud CLI" "gcloud"
check_tool "Google Workspace CLI" "gws"
check_tool "Gemini CLI" "gemini"

echo ""
echo "Next steps:"
echo "  - gcloud: Run 'gcloud init' to configure your Google Cloud project"
echo "  - gws:    Run 'gws auth login' to authenticate with Google Workspace"
echo "  - gemini: Run 'gemini' to start using Gemini AI in your terminal"
echo ""
