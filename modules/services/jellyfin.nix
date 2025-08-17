{ config, pkgs, lib, ... }:

{
  # Enable Jellyfin service
  services.jellyfin = {
    enable = true;
    
    # User and group for Jellyfin
    user = "jellyfin";
    group = "jellyfin";
    
    # Open firewall ports
    openFirewall = true;
    
    # Enable hardware acceleration
    # hardwareAcceleration = "nvidia"; # Commented out - option doesn't exist in this NixOS version
    
    # Configuration directory
    # dataDir = "/var/lib/jellyfin"; # Commented out - option doesn't exist in this NixOS version
    
    # Cache directory (use SSD for better performance)
    # cacheDir = "/mnt/fast/jellyfin/cache"; # Commented out - option doesn't exist in this NixOS version
    
    # Log directory
    # logDir = "/var/log/jellyfin"; # Commented out - option doesn't exist in this NixOS version
    
    # Media directories
    # mediaDirs = [
    #   "/mnt/media"      # 8TB HDD - primary media
    #   "/mnt/fast/media" # 2TB SSD - active media
    #   "/mnt/storage"    # 1TB HDD - additional media
    # ]; # Commented out - option doesn't exist in this NixOS version
    
    # Transcoding settings
    # transcodingSettings = {
    #   # Enable hardware transcoding
    #   EnableHardwareTranscoding = true;
    #   
    #   # NVIDIA transcoding
    #   EnableNvenc = true;
    #   EnableNvdec = true;
    #   
    #   # Transcoding paths
    #   TranscodingTempPath = "/mnt/fast/jellyfin/transcoding";
    #   TranscodingTempPathSize = 10; # GB
    #   
    #   # Quality settings
    #   MaxTranscodingBitrate = 100000000; # 100 Mbps
    #   MaxTranscodingThreads = 4;
    # }; # Commented out - option doesn't exist in this NixOS version
  };

  # Create necessary directories
  systemd.tmpfiles.rules = [
    "d /mnt/fast/jellyfin 0755 jellyfin jellyfin -"
    "d /mnt/fast/jellyfin/cache 0755 jellyfin jellyfin -"
    "d /mnt/fast/jellyfin/transcoding 0755 jellyfin jellyfin -"
    "d /mnt/fast/media 0755 jellyfin jellyfin -"
    "d /mnt/media 0755 jellyfin jellyfin -"
    "d /mnt/storage 0755 jellyfin jellyfin -"
  ];

  # Jellyfin packages
  environment.systemPackages = with pkgs; [
    # Media tools
    ffmpeg
    mediainfo
    mkvtoolnix
    
    # Jellyfin CLI tools
    jellyfin-ffmpeg
    
    # Monitoring tools
    nvtop
    htop
    iotop
  ];

  # Enable systemd user services for Jellyfin
  systemd.user.services.jellyfin = {
    description = "Jellyfin Media Server";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.jellyfin}/bin/jellyfin";
      Restart = "always";
      RestartSec = 10;
      User = "jellyfin";
      Group = "jellyfin";
      Environment = [
        "JELLYFIN_DATA_DIR=/var/lib/jellyfin"
        "JELLYFIN_CACHE_DIR=/mnt/fast/jellyfin/cache"
        "JELLYFIN_LOG_DIR=/var/log/jellyfin"
        "JELLYFIN_TRANSCODING_TEMP_PATH=/mnt/fast/jellyfin/transcoding"
      ];
      LimitNOFILE = 65536;
      LimitNPROC = 4096;
    };
  };

  # Jellyfin optimization
  boot.kernelParams = [
    # Increase file descriptor limits
    "fs.file-max=65536"
    
    # Optimize for media streaming
    "vm.swappiness=10"
    "vm.dirty_ratio=15"
    "vm.dirty_background_ratio=5"
  ];

  # System limits for Jellyfin
  security.pam.loginLimits = [
    {
      domain = "jellyfin";
      item = "nofile";
      type = "soft";
      value = "65536";
    }
    {
      domain = "jellyfin";
      item = "nofile";
      type = "hard";
      value = "65536";
    }
    {
      domain = "jellyfin";
      item = "nproc";
      type = "soft";
      value = "4096";
    }
    {
      domain = "jellyfin";
      item = "nproc";
      type = "hard";
      value = "4096";
    }
  ];

  # Enable Jellyfin web interface
  services.nginx = {
    enable = true;
    virtualHosts."jellyfin.local" = {
      locations."/" = {
        proxyPass = "http://localhost:8096";
        proxyWebsockets = true;
        extraConfig = ''
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
          proxy_set_header X-Forwarded-Proto $scheme;
        '';
      };
    };
  };

  # Jellyfin monitoring script
  environment.etc."local/jellyfin-monitor.sh" = {
    text = ''
      #!/bin/bash
      echo "=== Jellyfin Status Check ==="
      echo "Date: $(date)"
      echo ""
      
      echo "=== Service Status ==="
      systemctl status jellyfin --no-pager -l
      echo ""
      
      echo "=== Process Info ==="
      ps aux | grep jellyfin | grep -v grep
      echo ""
      
      echo "=== Port Status ==="
      netstat -tlnp | grep :8096
      echo ""
      
      echo "=== GPU Usage ==="
      nvidia-smi --query-gpu=name,utilization.gpu,memory.used,memory.total --format=csv
      echo ""
      
      echo "=== Storage Usage ==="
      df -h | grep -E "(mnt|jellyfin)"
      echo ""
      
      echo "=== Memory Usage ==="
      free -h
      echo ""
      
      echo "=== Jellyfin Logs (last 20 lines) ==="
      tail -20 /var/log/jellyfin/jellyfin.log 2>/dev/null || echo "Log file not found"
    '';
    mode = "0755";
  };

  # Jellyfin setup script
  environment.etc."local/jellyfin-setup.sh" = {
    text = ''
      #!/bin/bash
      echo "=== Jellyfin Setup Helper ==="
      echo ""
      
      echo "1. Start Jellyfin service:"
      echo "   sudo systemctl enable jellyfin"
      echo "   sudo systemctl start jellyfin"
      echo ""
      
      echo "2. Access web interface:"
      echo "   http://localhost:8096"
      echo ""
      
      echo "3. Complete initial setup in browser"
      echo ""
      
      echo "4. Configure media libraries:"
      echo "   - /mnt/media (8TB HDD)"
      echo "   - /mnt/fast/media (2TB SSD)"
      echo "   - /mnt/storage (1TB HDD)"
      echo ""
      
      echo "5. Test hardware transcoding:"
      echo "   nvidia-smi"
      echo "   nvtop"
      echo ""
      
      echo "6. Monitor service:"
      echo "   sudo /etc/local/jellyfin-monitor.sh"
    '';
    mode = "0755";
  };
} 