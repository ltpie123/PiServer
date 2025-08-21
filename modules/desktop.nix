{ config, pkgs, lib, ... }:

{
  # Enable X11 and display manager
  services.xserver = {
    enable = true;
    displayManager.lightdm.enable = true;
    desktopManager.xfce.enable = true;
    
    # Enable touchpad support if needed
    # Note: libinput.enable moved to services.libinput.enable in NixOS 24.11
    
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
  
  # Enable libinput for touchpad support
  services.libinput.enable = true;

  # Desktop packages - simplified configuration
  # Note: Package exclusions can be configured later if needed

  # Additional desktop applications
  environment.systemPackages = with pkgs; [
    # File manager
    xfce.thunar
    
    # Terminal
    xfce.xfce4-terminal
    
    # Browser
    firefox
    
    # Media player
    vlc
    mpv
    
    # System monitoring
    htop
    
    # Archive tools
    file-roller
    p7zip
    
    # Image viewer
    xfce.ristretto
    
    # Text editor
    xfce.mousepad
    
    # Calculator
    speedcrunch
    
    # Screenshot tool
    xfce.xfce4-screenshooter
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