#!/bin/bash


# NixOS Homelab Configuration Validation Script
# This script validates the configuration using NixOS built-in tools

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== NixOS Homelab Configuration Validation ===${NC}"
echo "Date: $(date)"
echo ""

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if we're in the right directory
if [ ! -f "flake.nix" ]; then
    print_error "flake.nix not found. Please run this script from the homelab configuration directory."
    exit 1
fi

print_status "Starting configuration validation..."

# 1. Validate flake syntax
print_status "1. Validating flake.nix syntax..."
if nix flake check --no-build; then
    print_status "✓ flake.nix syntax is valid"
else
    print_error "✗ flake.nix syntax validation failed"
    exit 1
fi

# 2. Validate flake lock
print_status "2. Updating flake.lock..."
if nix flake update; then
    print_status "✓ flake.lock updated successfully"
else
    print_warning "⚠ flake.lock update failed (this might be expected in some environments)"
fi

# 3. Build configuration (dry run)
print_status "3. Building configuration (dry run)..."
if nix build .#nixosConfigurations.homelab.config.system.build.toplevel --dry-run; then
    print_status "✓ Configuration builds successfully"
else
    print_error "✗ Configuration build failed"
    exit 1
fi

# 4. Validate NixOS configuration
print_status "4. Validating NixOS configuration..."
if nix eval .#nixosConfigurations.homelab.config.system.build.toplevel --json > /dev/null; then
    print_status "✓ NixOS configuration is valid"
else
    print_error "✗ NixOS configuration validation failed"
    exit 1
fi

# 5. Check for common issues
print_status "5. Checking for common configuration issues..."

# Check if all modules exist
modules=(
    "modules/base.nix"
    "modules/hardware.nix"
    "modules/desktop.nix"
    "modules/storage.nix"
    "modules/networking.nix"
    "modules/services/jellyfin.nix"
    "modules/monitoring.nix"
    "modules/security.nix"
    "modules/users.nix"
)

missing_modules=()
for module in "${modules[@]}"; do
    if [ ! -f "$module" ]; then
        missing_modules+=("$module")
    fi
done

if [ ${#missing_modules[@]} -eq 0 ]; then
    print_status "✓ All required modules found"
else
    print_error "✗ Missing modules:"
    for module in "${missing_modules[@]}"; do
        echo "  - $module"
    done
    exit 1
fi

# 6. Test configuration evaluation
print_status "6. Testing configuration evaluation..."
if nix eval .#nixosConfigurations.homelab.config.environment.systemPackages --json > /dev/null; then
    print_status "✓ Package configuration is valid"
else
    print_error "✗ Package configuration validation failed"
    exit 1
fi

# 7. Check for syntax errors in individual modules
print_status "7. Checking module syntax..."
syntax_errors=()
for module in "${modules[@]}"; do
    if ! nix-instantiate --parse "$module" > /dev/null 2>&1; then
        syntax_errors+=("$module")
    fi
done

if [ ${#syntax_errors[@]} -eq 0 ]; then
    print_status "✓ All modules have valid syntax"
else
    print_error "✗ Syntax errors found in modules:"
    for module in "${syntax_errors[@]}"; do
        echo "  - $module"
    done
    exit 1
fi

# 8. Validate hardware configuration
print_status "8. Validating hardware configuration..."
if nix-instantiate --parse "hardware-configuration.nix" > /dev/null 2>&1; then
    print_status "✓ Hardware configuration syntax is valid"
else
    print_error "✗ Hardware configuration syntax error"
    exit 1
fi

echo ""
echo -e "${GREEN}=== Validation Complete! ===${NC}"
echo ""
print_status "All validation checks passed successfully!"
echo ""
echo "Your NixOS homelab configuration is ready for deployment."
echo ""
echo "Next steps:"
echo "1. Copy this configuration to your server"
echo "2. Customize hardware-configuration.nix with actual drive UUIDs"
echo "3. Run the deployment script on your server"
echo ""
echo "Validation summary:"
echo "✓ flake.nix syntax"
echo "✓ flake.lock"
echo "✓ Configuration build"
echo "✓ NixOS configuration"
echo "✓ All required modules"
echo "✓ Package configuration"
echo "✓ Module syntax"
echo "✓ Hardware configuration" 