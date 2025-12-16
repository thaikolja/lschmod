#!/bin/bash

# Installer for lschmod - A Bash script for displaying file structures with chmod permissions
# Copyright (c) 2025 Kolja Nolte <kolja.nolte@gmail.com>
# License: MIT

set -euo pipefail

# Configuration
SCRIPT_NAME="lschmod"
REPO_URL="https://gitlab.com/thaikolja/lschmod"
INSTALL_DIR="/usr/local/bin"
VERSION="1.0.0"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored messages
print_error() {
    echo -e "${RED}Error: $1${NC}" >&2
}

print_success() {
    echo -e "${GREEN}$1${NC}"
}

print_warning() {
    echo -e "${YELLOW}Warning: $1${NC}"
}

# Function to display version
show_version() {
    echo "lschmod installer v${VERSION}"
    exit 0
}

# Function to display usage
show_usage() {
    cat << EOF
Usage: $0 [OPTIONS]

Install lschmod to your system.

OPTIONS:
    -d, --dir PATH      Installation directory (default: /usr/local/bin)
    -v, --version       Show version information
    -h, --help          Show this help message

Examples:
    $0                  # Install to default location
    $0 -d ~/bin         # Install to custom directory
EOF
    exit 0
}

# Function to detect the correct branch
detect_branch() {
    local branches=("main" "master")

    for branch in "${branches[@]}"; do
        if curl -fsSL --head "${REPO_URL}/-/raw/${branch}/${SCRIPT_NAME}.sh" >/dev/null 2>&1; then
            echo "$branch"
            return 0
        fi
    done

    print_error "Could not detect repository branch"
    return 1
}

# Function to check if required tools are available
check_dependencies() {
    local missing_tools=()

    # Check for download tool
    if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
        missing_tools+=("curl or wget")
    fi

    # Check for checksum tool
    if ! command -v sha256sum >/dev/null 2>&1 && ! command -v shasum >/dev/null 2>&1; then
        print_warning "No checksum utility found (sha256sum/shasum) - skipping verification"
    fi

    if [ ${#missing_tools[@]} -gt 0 ]; then
        print_error "Missing required tools: ${missing_tools[*]}"
        return 1
    fi

    return 0
}

# Function to download file
download_file() {
    local url="$1"
    local output="$2"

    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$output"
    elif command -v wget >/dev/null 2>&1; then
        wget -q "$url" -O "$output"
    else
        print_error "No download tool available"
        return 1
    fi
}

# Function to verify checksum
verify_checksum() {
    local file="$1"
    local checksum_url="$2"
    local temp_checksum
    temp_checksum=$(mktemp)

    # Download checksum file if it exists
    if download_file "$checksum_url" "$temp_checksum" 2>/dev/null; then
        local expected_hash
        expected_hash=$(cat "$temp_checksum" | awk '{print $1}')

        local actual_hash
        if command -v sha256sum >/dev/null 2>&1; then
            actual_hash=$(sha256sum "$file" | awk '{print $1}')
        elif command -v shasum >/dev/null 2>&1; then
            actual_hash=$(shasum -a 256 "$file" | awk '{print $1}')
        else
            rm -f "$temp_checksum"
            return 0  # Skip verification if no tool available
        fi

        rm -f "$temp_checksum"

        if [ "$expected_hash" != "$actual_hash" ]; then
            print_error "Checksum verification failed"
            return 1
        fi

        print_success "Checksum verified"
    else
        print_warning "No checksum file available - skipping verification"
    fi

    return 0
}

# Parse command line arguments
CUSTOM_DIR=""
while [[ $# -gt 0 ]]; do
    case $1 in
        -d|--dir)
            if [[ -n "$2" && "$2" != -* ]]; then
                CUSTOM_DIR="$2"
                shift 2
            else
                print_error "--dir requires a directory path"
                show_usage
            fi
            ;;
        -v|--version)
            show_version
            ;;
        -h|--help)
            show_usage
            ;;
        *)
            print_error "Unknown option: $1"
            show_usage
            ;;
    esac
done

# Use custom directory if provided
if [ -n "$CUSTOM_DIR" ]; then
    INSTALL_DIR="$CUSTOM_DIR"
fi

# Main installation process
main() {
    echo "Installing ${SCRIPT_NAME}..."

    # Check dependencies
    if ! check_dependencies; then
        exit 1
    fi

    # Detect correct branch
    print_warning "Detecting repository branch..."
    local branch
    if ! branch=$(detect_branch); then
        exit 1
    fi
    print_success "Using branch: $branch"

    # Construct URLs
    local script_url="${REPO_URL}/-/raw/${branch}/${SCRIPT_NAME}.sh"
    local checksum_url="${REPO_URL}/-/raw/${branch}/${SCRIPT_NAME}.sh.sha256"

    # Create temporary file
    local temp_file
    temp_file=$(mktemp) || {
        print_error "Failed to create temporary file"
        exit 1
    }

    # Ensure cleanup on exit
    trap 'rm -f "$temp_file"' EXIT

    # Download script
    echo "Downloading ${SCRIPT_NAME}..."
    if ! download_file "$script_url" "$temp_file"; then
        print_error "Failed to download ${SCRIPT_NAME}"
        exit 1
    fi

    # Verify checksum if available
    verify_checksum "$temp_file" "$checksum_url"

    # Create installation directory if it doesn't exist
    if [ ! -d "$INSTALL_DIR" ]; then
        echo "Creating installation directory: $INSTALL_DIR"
        if ! mkdir -p "$INSTALL_DIR" 2>/dev/null; then
            print_error "Failed to create directory $INSTALL_DIR (try with sudo)"
            exit 1
        fi
    fi

    # Check write permissions
    if [ ! -w "$INSTALL_DIR" ]; then
        print_error "No write permission for $INSTALL_DIR (try with sudo)"
        exit 1
    fi

    # Install script
    local install_path="${INSTALL_DIR}/${SCRIPT_NAME}"
    if ! cp "$temp_file" "$install_path"; then
        print_error "Failed to install ${SCRIPT_NAME}"
        exit 1
    fi

    # Make executable
    if ! chmod +x "$install_path"; then
        print_error "Failed to make ${SCRIPT_NAME} executable"
        exit 1
    fi

    print_success "Successfully installed ${SCRIPT_NAME} to ${install_path}"

    # Check if installation directory is in PATH
    if [[ ":$PATH:" != *":${INSTALL_DIR}:"* ]]; then
        print_warning "${INSTALL_DIR} is not in your PATH"
        echo "Add it to your PATH by adding this line to your ~/.bashrc or ~/.zshrc:"
        echo "  export PATH=\"\$PATH:${INSTALL_DIR}\""
    fi

    echo ""
    echo "Run '${SCRIPT_NAME} --help' to get started"
}

main
