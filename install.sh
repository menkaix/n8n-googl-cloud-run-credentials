#!/bin/bash

# Installation script for n8n Google Cloud Identity Token Credential
# Usage: ./install.sh [custom_path] [--cached]

set -e

echo "🚀 n8n Google Cloud Identity Token - Installation Script"
echo "=========================================================="
echo ""

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Check if running with bash
if [ -z "$BASH_VERSION" ]; then
    print_error "This script requires bash. Please run with: bash install.sh"
    exit 1
fi

# Parse arguments
INSTALL_CACHED=false
CUSTOM_PATH=""

for arg in "$@"; do
    case $arg in
        --cached)
            INSTALL_CACHED=true
            shift
            ;;
        --help|-h)
            echo "Usage: ./install.sh [custom_path] [--cached]"
            echo ""
            echo "Options:"
            echo "  custom_path    Custom n8n directory (default: auto-detect)"
            echo "  --cached       Install cached version (v2) instead of standard"
            echo "  --help, -h     Show this help message"
            echo ""
            echo "Examples:"
            echo "  ./install.sh                           # Auto-detect and install standard"
            echo "  ./install.sh --cached                  # Auto-detect and install cached"
            echo "  ./install.sh /custom/path              # Install standard to custom path"
            echo "  ./install.sh /custom/path --cached     # Install cached to custom path"
            exit 0
            ;;
        *)
            if [ -z "$CUSTOM_PATH" ]; then
                CUSTOM_PATH="$arg"
            fi
            ;;
    esac
done

# Determine installation path
if [ -n "$CUSTOM_PATH" ]; then
    N8N_CUSTOM_PATH="$CUSTOM_PATH"
    print_info "Using custom path: $N8N_CUSTOM_PATH"
else
    # Try to auto-detect n8n custom directory
    if [ -d "$HOME/.n8n/custom" ]; then
        N8N_CUSTOM_PATH="$HOME/.n8n/custom"
        print_info "Detected n8n custom directory: $N8N_CUSTOM_PATH"
    elif [ -d "/home/node/.n8n/custom" ]; then
        N8N_CUSTOM_PATH="/home/node/.n8n/custom"
        print_info "Detected Docker n8n custom directory: $N8N_CUSTOM_PATH"
    else
        print_error "Could not auto-detect n8n custom directory"
        print_info "Please specify the path manually:"
        echo "  ./install.sh /path/to/n8n/custom"
        echo ""
        print_info "Common paths:"
        echo "  - Local:  ~/.n8n/custom"
        echo "  - Docker: /home/node/.n8n/custom"
        exit 1
    fi
fi

# Create credentials directory if it doesn't exist
CREDENTIALS_PATH="$N8N_CUSTOM_PATH/credentials"
if [ ! -d "$CREDENTIALS_PATH" ]; then
    print_info "Creating credentials directory..."
    mkdir -p "$CREDENTIALS_PATH"
    print_success "Created: $CREDENTIALS_PATH"
else
    print_success "Credentials directory exists: $CREDENTIALS_PATH"
fi

# Determine which version to install
if [ "$INSTALL_CACHED" = true ]; then
    SOURCE_FILE="credentials/GoogleCloudIdentityToken.credentials.v2.ts"
    DEST_FILE="$CREDENTIALS_PATH/GoogleCloudIdentityToken.credentials.v2.ts"
    VERSION_NAME="Cached (v2)"
else
    SOURCE_FILE="credentials/GoogleCloudIdentityToken.credentials.ts"
    DEST_FILE="$CREDENTIALS_PATH/GoogleCloudIdentityToken.credentials.ts"
    VERSION_NAME="Standard"
fi

# Check if source file exists
if [ ! -f "$SOURCE_FILE" ]; then
    print_error "Source file not found: $SOURCE_FILE"
    print_info "Make sure you're running this script from the project root directory"
    exit 1
fi

# Check if destination file already exists
if [ -f "$DEST_FILE" ]; then
    print_warning "Credential file already exists: $DEST_FILE"
    read -p "Do you want to overwrite it? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Installation cancelled"
        exit 0
    fi
fi

# Copy the credential file
print_info "Installing $VERSION_NAME version..."
cp "$SOURCE_FILE" "$DEST_FILE"
print_success "Installed: $DEST_FILE"

# Set permissions
chmod 644 "$DEST_FILE"
print_success "Set permissions: 644"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
print_success "Installation completed successfully!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Display next steps
echo "📋 Next Steps:"
echo ""
echo "1. Restart n8n to load the credential:"
if [ -d "/home/node/.n8n" ]; then
    echo "   ${BLUE}docker restart n8n-container${NC}"
    echo "   or"
    echo "   ${BLUE}docker-compose restart n8n${NC}"
else
    echo "   ${BLUE}n8n restart${NC}"
    echo "   or"
    echo "   ${BLUE}systemctl restart n8n${NC}"
fi
echo ""

echo "2. Configure the credential in n8n:"
echo "   - Go to Settings → Credentials"
if [ "$INSTALL_CACHED" = true ]; then
    echo "   - Look for 'Google Cloud Identity Token (Cached)'"
else
    echo "   - Look for 'Google Cloud Identity Token'"
fi
echo "   - Click 'Add Credential'"
echo "   - Fill in your Service Account JSON and Target Audience"
echo ""

echo "3. Use in HTTP Request nodes:"
echo "   - Select 'Predefined Credential Type'"
if [ "$INSTALL_CACHED" = true ]; then
    echo "   - Choose 'Google Cloud Identity Token (Cached)'"
else
    echo "   - Choose 'Google Cloud Identity Token'"
fi
echo "   - Select your configured credential"
echo ""

echo "📚 Documentation:"
echo "   - README.md      - Complete guide"
echo "   - QUICKSTART.md  - Fast start (6 minutes)"
echo "   - EXAMPLES.md    - Real-world examples"
echo "   - VERSIONS.md    - Version comparison"
echo ""

if [ "$INSTALL_CACHED" = false ]; then
    print_info "Tip: For high-volume production use, consider installing the cached version:"
    echo "      ${BLUE}./install.sh --cached${NC}"
    echo ""
fi

echo "🔗 Need help? Check the documentation or open an issue on GitHub"
echo ""

# Optional: Offer to install the other version too
if [ "$INSTALL_CACHED" = true ]; then
    OTHER_VERSION="standard"
    OTHER_FLAG=""
else
    OTHER_VERSION="cached"
    OTHER_FLAG="--cached"
fi

read -p "Would you like to install the $OTHER_VERSION version as well? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    print_info "Installing $OTHER_VERSION version..."

    if [ "$INSTALL_CACHED" = true ]; then
        SOURCE_FILE2="credentials/GoogleCloudIdentityToken.credentials.ts"
        DEST_FILE2="$CREDENTIALS_PATH/GoogleCloudIdentityToken.credentials.ts"
    else
        SOURCE_FILE2="credentials/GoogleCloudIdentityToken.credentials.v2.ts"
        DEST_FILE2="$CREDENTIALS_PATH/GoogleCloudIdentityToken.credentials.v2.ts"
    fi

    if [ -f "$SOURCE_FILE2" ]; then
        cp "$SOURCE_FILE2" "$DEST_FILE2"
        chmod 644 "$DEST_FILE2"
        print_success "Installed both versions!"
        echo ""
        print_info "Both credential types will be available in n8n after restart"
    else
        print_error "Could not find $OTHER_VERSION version file"
    fi
fi

echo ""
print_success "Installation complete! Don't forget to restart n8n."
echo ""
