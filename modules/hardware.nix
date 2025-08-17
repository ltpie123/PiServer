{ config, pkgs, lib, ... }:

{
  # Enable NVIDIA drivers
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    open = false;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Enable OpenGL
  hardware.opengl = {
    enable = true;
    driSupport = true;
    driSupport32Bit = true;
  };

  # Enable CUDA for GPU computing
  # hardware.cuda = {
  #   enable = true;
  #   nvidia = true;
  # }; # Commented out - option doesn't exist in this NixOS version

  # Hardware monitoring and management
  services = {
    # Enable SMART monitoring
    smartd = {
      enable = true;
      notifications.mail.enable = false;
      notifications.test = true;
    };
    
    # Enable hardware monitoring
    # lm_sensors = {
    #   enable = true;
    # }; # Commented out - option doesn't exist in this NixOS version
  };

  # Hardware-specific services
  systemd.services = {
    # Enable hardware monitoring
    "lm_sensors" = {
      description = "Hardware monitoring sensors";
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${pkgs.lm_sensors}/bin/sensors-detect --auto";
        RemainAfterExit = true;
      };
    };
  };

  # Hardware packages
  environment.systemPackages = with pkgs; [
    # GPU monitoring (generic)
    nvtop
    
    # CPU monitoring
    cpufrequtils
    stress-ng
    
    # Memory monitoring
    memtest86plus
    
    # Storage monitoring
    smartmontools
    hdparm
    iotop
  ];

  # System optimization
  boot.kernelParams = [
    # AMD CPU optimization
    "amd_iommu=on"
    "iommu=pt"
    
    # Performance optimization
    "elevator=deadline"
    "scsi_mod.use_blk_mq=1"
    
    # Memory optimization
    "vm.swappiness=10"
    "vm.dirty_ratio=15"
    "vm.dirty_background_ratio=5"
    
    # Network optimization
    "net.core.rmem_max=16777216"
    "net.core.wmem_max=16777216"
    "net.ipv4.tcp_congestion_control=bbr"
  ];

  # Hardware configuration script
  environment.etc."local/hardware-info.sh" = {
    text = ''
      #!/bin/bash
      echo "=== Hardware Information ==="
      echo "Date: $(date)"
      echo ""
      
      echo "=== CPU Information ==="
      lscpu | grep -E "(Model name|CPU\(s\)|Thread|Core|Socket)"
      echo ""
      
      echo "=== Memory Information ==="
      free -h
      echo ""
      
      echo "=== GPU Information ==="
      lspci | grep -i vga
      echo ""
      
      echo "=== Storage Devices ==="
      lsblk -f
      echo ""
      
      echo "=== SMART Status ==="
      for device in /dev/sd[a-z]; do
        if [ -b "\$device" ]; then
          echo "Device: \$device"
          smartctl -H "\$device" 2>/dev/null | grep -E "(SMART overall-health|Temperature|Power_On_Hours)" || echo "SMART not available"
          echo ""
        fi
      done
      
      echo "=== System Temperature ==="
      sensors 2>/dev/null | grep -E "(temp|fan)" || echo "Sensors not available"
      echo ""
      
      echo "=== USB Devices ==="
      lsusb
      echo ""
      
      echo "=== PCI Devices ==="
      lspci | grep -E "(VGA|Audio|Network|Storage)"
    '';
    mode = "0755";
  };
} 