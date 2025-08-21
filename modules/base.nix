{ config, pkgs, lib, ... }:

{
  # Enable experimental features for newer packages
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Allow unfree packages (needed for NVIDIA drivers)
  nixpkgs.config.allowUnfree = true;

  # Boot configuration
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # System packages
  environment.systemPackages = with pkgs; [
    # System utilities
    htop
    neofetch
    smartmontools
    
    # File management
    ntfs3g
    exfat
    gparted
    
    # Media tools
    ffmpeg
    mediainfo
    
    # Network tools
    iperf3
    speedtest-cli
    
    # Development
    git
    vim
    wget
    curl
    
    # System monitoring
    lm_sensors
    hwloc
    pciutils
    usbutils
  ];

  # System settings
  time.timeZone = "America/New_York"; # Change to your timezone
  i18n.defaultLocale = "en_US.UTF-8";
  
  # Enable sound (using PipeWire by default in NixOS 24.11)
  # Note: sound.enable is deprecated, PipeWire is enabled by default

  # System optimization
  powerManagement.cpuFreqGovernor = "performance";
  
  # Enable TRIM for SSDs
  services.fstrim.enable = true;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  system.stateVersion = "24.11"; # Did you read the comment?
} 