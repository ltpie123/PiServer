#!/bin/bash

# NixOS Homelab Deployment Script
# This script helps deploy the homelab configuration to an existing NixOS system

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
CONFIG_DIR="/etc/nixos/homelab"
BACKUP_DIR="/etc/nixos/backup"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

echo -e "${BLUE}=== NixOS Homelab Deployment Script ===${NC}"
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

# Check if running as root
if [[ $EUID -ne 0 ]]; then
    print_error "This script must be run as root (use sudo)"
    exit 1
fi

# Check if NixOS is installed
if ! command -v nixos-rebuild &> /dev/null; then
    print_error "NixOS is not installed or nixos-rebuild not found"
    exit 1
fi

print_status "NixOS detected, proceeding with deployment..."

# Create backup directory
print_status "Creating backup directory..."
mkdir -p "$BACKUP_DIR"

# Backup current configuration
print_status "Backing up current NixOS configuration..."
if [ -d "/etc/nixos" ]; then
    tar -czf "$BACKUP_DIR/nixos_backup_$TIMESTAMP.tar.gz" -C /etc nixos
    print_status "Backup saved to: $BACKUP_DIR/nixos_backup_$TIMESTAMP.tar.gz"
else
    print_warning "No existing /etc/nixos directory found"
fi

# Check if configuration directory exists
if [ ! -d "$CONFIG_DIR" ]; then
    print_error "Configuration directory not found: $CONFIG_DIR"
    print_status "Please clone or copy the homelab configuration to $CONFIG_DIR first"
    exit 1
fi

# Check for required files
required_files=("flake.nix" "hardware-configuration.nix" "modules/base.nix")
for file in "${required_files[@]}"; do
    if [ ! -f "$CONFIG_DIR/$file" ]; then
        print_error "Required file not found: $file"
        exit 1
    fi
done

print_status "All required configuration files found"

# Create symlink to configuration
print_status "Setting up configuration symlink..."
if [ -L "/etc/nixos/configuration.nix" ]; then
    rm "/etc/nixos/configuration.nix"
fi

if [ -f "/etc/nixos/configuration.nix" ]; then
    mv "/etc/nixos/configuration.nix" "/etc/nixos/configuration.nix.backup.$TIMESTAMP"
    print_status "Existing configuration backed up to: /etc/nixos/configuration.nix.backup.$TIMESTAMP"
fi

# Create minimal configuration.nix that imports our flake
cat > "/etc/nixos/configuration.nix" << 'EOF'
{ config, pkgs, lib, ... }:

{
  imports = [
    ./homelab/flake.nix
  ];
  
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  system.stateVersion = "23.11";
}
EOF

print_status "Created minimal configuration.nix"

# Test configuration
print_status "Testing configuration..."
if nixos-rebuild build; then
    print_status "Configuration test passed"
else
    print_error "Configuration test failed"
    print_status "Restoring backup..."
    if [ -f "/etc/nixos/configuration.nix.backup.$TIMESTAMP" ]; then
        mv "/etc/nixos/configuration.nix.backup.$TIMESTAMP" "/etc/nixos/configuration.nix"
    fi
    exit 1
fi

# Ask for confirmation before applying
echo ""
echo -e "${YELLOW}Configuration test passed!${NC}"
echo "The configuration is ready to be applied."
echo ""
echo "This will:"
echo "- Install NVIDIA drivers and CUDA"
echo "- Set up KDE Plasma desktop"
echo "- Configure Jellyfin media server"
echo "- Set up storage management"
echo "- Configure networking and firewall"
echo "- Apply security hardening"
echo ""
read -p "Do you want to apply the configuration now? (y/N): " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_status "Applying configuration..."
    
    # Apply configuration
    if nixos-rebuild switch; then
        print_status "Configuration applied successfully!"
        echo ""
        echo -e "${GREEN}=== Deployment Complete! ===${NC}"
        echo ""
        echo "Next steps:"
        echo "1. Reboot the system: sudo reboot"
        echo "2. Log in with your user account"
        echo "3. Configure storage drives: sudo /etc/local/storage-setup.sh"
        echo "4. Set up Jellyfin: sudo /etc/local/jellyfin-setup.sh"
        echo "5. Add your SSH keys to modules/users.nix"
        echo ""
        echo "Monitoring commands:"
        echo "- System health: sudo /etc/local/system-monitor.sh"
        echo "- Hardware info: sudo /etc/local/hardware-info.sh"
        echo "- Jellyfin status: sudo /etc/local/jellyfin-monitor.sh"
        echo ""
        echo "Configuration files are in: $CONFIG_DIR"
        echo "Backup is saved in: $BACKUP_DIR"
        
    else
        print_error "Configuration application failed"
        print_status "Restoring backup..."
        if [ -f "/etc/nixos/configuration.nix.backup.$TIMESTAMP" ]; then
            mv "/etc/nixos/configuration.nix.backup.$TIMESTAMP" "/etc/nixos/configuration.nix"
        fi
        exit 1
    fi
else
    print_status "Configuration not applied"
    print_status "You can apply it later with: sudo nixos-rebuild switch"
    print_status "Configuration files are ready in: $CONFIG_DIR"
fi

echo ""
print_status "Deployment script completed" 