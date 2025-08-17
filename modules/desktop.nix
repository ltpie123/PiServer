{ config, pkgs, lib, ... }:

{
  # Enable X11 and display manager
  services.xserver = {
    enable = true;
    displayManager.lightdm.enable = true;
    desktopManager.xfce.enable = true;
    
    # Enable touchpad support if needed
    libinput.enable = true;
    
    # Configure X11 settings
    xkb.layout = "us";
    xkb.variant = "";
  };

  # Enable printing
  services.printing.enable = true;
  services.avahi = {
    enable = true;
    # nssmdns4 = true; # Commented out - option doesn't exist in this NixOS version
  };

  # Enable Bluetooth
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Desktop packages - simplified configuration
  # Note: Package exclusions can be configured later if needed

  # Additional desktop applications
  environment.systemPackages = with pkgs; [
    # File manager
    dolphin
    
    # Terminal
    alacritty
    
    # Browser
    firefox
    
    # Media player
    vlc
    mpv
    
    # System monitoring
    htop
    
    # Archive tools
    ark
    p7zip
    
    # Image viewer
    gwenview
    
    # Text editor
    kate
    
    # Calculator
    kcalc
    
    # Screenshot tool
    spectacle
  ];

  # Enable power management
  services.power-profiles-daemon.enable = true;
  
  # Enable automatic screen locking
  # services.xserver.desktopManager.plasma5.extraConfig = ''
  #   [Daemon]
  #   Autolock=false
  #   LockOnResume=false
  # ''; # Commented out - option doesn't exist in this NixOS version

  # Enable KDE Connect for mobile integration
  programs.kdeconnect.enable = true;
} 