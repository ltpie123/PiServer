{
  description = "NixOS Homelab Configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-23.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-23.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
  };

  outputs = { self, nixpkgs, home-manager, nixos-hardware }: {
    nixosConfigurations = {
      homelab = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          # Base system configuration
          ./modules/base.nix
          
          # Hardware configuration
          ./modules/hardware.nix
          
          # Desktop environment
          ./modules/desktop.nix
          
          # Storage configuration
          ./modules/storage.nix
          
          # Networking
          ./modules/networking.nix
          
          # Jellyfin media server
          ./modules/services/jellyfin.nix
          
          # Monitoring and maintenance
          ./modules/monitoring.nix
          
          # Security and hardening
          ./modules/security.nix
          
          # User management
          ./modules/users.nix
          
          # Hardware-specific overrides
          ./hardware-configuration.nix
        ];
      };
    };
  };
} 