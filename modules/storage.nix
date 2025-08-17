{ config, pkgs, lib, ... }:

{
  # Enable additional filesystem support
  boot.supportedFilesystems = lib.mkForce [
    "ntfs"
    "ext4"
    "btrfs"
    "xfs"
    "exfat"
    "vfat"
  ];

  # Enable UDEV rules for storage devices
  services.udev.packages = with pkgs; [
    smartmontools
  ];

  # Storage packages
  environment.systemPackages = with pkgs; [
    # Disk management
    gparted
    parted
    # gdisk # Commented out - package doesn't exist
    
    # Filesystem tools
    ntfs3g
    exfatprogs
    btrfs-progs
    xfsprogs
    
    # Monitoring tools
    smartmontools
    hdparm
    iotop
    
    # Benchmarking
    fio
    hdparm
    
    # Backup tools
    rsync
    rclone
  ];

  # Mount points for storage drives
  # Note: These will need to be configured after installation
  # based on your actual device names and UUIDs
  
  # Example mount configuration (uncomment and modify as needed):
  # fileSystems."/mnt/media" = {
  #   device = "/dev/disk/by-uuid/YOUR-8TB-UUID";
  #   fsType = "ext4";
  #   options = [ "defaults" "noatime" ];
  # };
  
  # fileSystems."/mnt/fast" = {
  #   device = "/dev/disk/by-uuid/YOUR-2TB-SSD-UUID";
  #   fsType = "ext4";
  #   options = [ "defaults" "noatime" "discard" ];
  # };
  
  # fileSystems."/mnt/storage" = {
  #   device = "/dev/disk/by-uuid/YOUR-1TB-HDD-UUID";
  #   fsType = "ext4";
  #   options = [ "defaults" "noatime" ];
  # };

  # Enable automatic mounting of removable drives
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # Storage optimization
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  # Enable LVM support if needed
  # boot.initrd.lvm.enable = true; # Commented out - option doesn't exist

  # Storage-related kernel parameters
  boot.kernelParams = [
    "elevator=deadline"  # Better I/O scheduler for HDDs
    "scsi_mod.use_blk_mq=1"  # Enable multiqueue for SCSI
  ];

  # Storage monitoring script
  environment.etc."local/storage-monitor.sh" = {
    text = ''
      #!/bin/bash
      echo "=== Storage Health Check ==="
      echo "Date: $(date)"
      echo ""
      
      echo "=== Disk Usage ==="
      df -h
      echo ""
      
      echo "=== SMART Status ==="
      smartctl -a /dev/sda | grep -E "(SMART overall-health|Temperature|Power_On_Hours)" || echo "SMART not available"
      echo ""
      
      echo "=== I/O Statistics ==="
      iostat -x 1 1
      echo ""
      
      echo "=== Mount Points ==="
      mount | grep -E "(ext4|ntfs|btrfs)"
      echo ""
      
      echo "=== Storage Performance ==="
      echo "Testing read performance..."
      dd if=/dev/zero of=/tmp/test bs=1M count=100 2>/dev/null
      dd if=/tmp/test of=/dev/null bs=1M count=100 2>/dev/null
      rm /tmp/test
    '';
    mode = "0755";
  };

  # Storage configuration script
  environment.etc."local/storage-setup.sh" = {
    text = ''
      #!/bin/bash
      echo "=== Storage Setup Helper ==="
      echo ""
      
      echo "Available drives:"
      lsblk -f
      echo ""
      
      echo "Drive UUIDs:"
      blkid
      echo ""
      
      echo "Current mount points:"
      mount | grep -E "(ext4|ntfs|btrfs)"
      echo ""
      
      echo "To add a drive to storage.nix:"
      echo "1. Get the UUID: blkid /dev/sdX"
      echo "2. Edit modules/storage.nix"
      echo "3. Add mount point configuration"
      echo "4. Run: sudo nixos-rebuild switch"
    '';
    mode = "0755";
  };
} 