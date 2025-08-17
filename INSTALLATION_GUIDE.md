# NixOS Homelab Installation Guide

## Pre-Installation Checklist

### Hardware Requirements
- [ ] AMD CPU (multi-core recommended)
- [ ] NVIDIA GPU (for hardware transcoding)
- [ ] M.2 drive for OS
- [ ] 2TB SSD for fast storage
- [ ] 1TB HDD for additional storage
- [ ] 8TB HDD for media storage
- [ ] NTFS drive with existing media (temporary)
- [ ] Minimum 8GB RAM (16GB+ recommended)
- [ ] Gigabit Ethernet connection

### Software Requirements
- [ ] NixOS ISO downloaded (latest stable)
- [ ] USB drive for boot media
- [ ] Network access during installation

## Installation Steps

### Step 1: Prepare Boot Media
1. Download NixOS ISO from https://nixos.org/download.html
2. Create bootable USB drive using your preferred tool
3. Boot from USB drive

### Step 2: Initial System Setup
1. Boot into NixOS live environment
2. Connect to network (wired connection recommended)
3. Update system: `nixos-rebuild switch --upgrade`

### Step 3: Partition and Format Drives
1. **Identify your drives:**
   ```bash
   lsblk -f
   fdisk -l
   ```

2. **Create partition layout:**
   - **M.2 Drive**: OS and boot (ext4)
   - **2TB SSD**: Fast storage (ext4 with TRIM)
   - **1TB HDD**: Additional storage (ext4)
   - **8TB HDD**: Media storage (ext4)

3. **Format drives:**
   ```bash
   # M.2 drive (example: /dev/nvme0n1)
   mkfs.ext4 /dev/nvme0n1p1
   
   # 2TB SSD (example: /dev/sda)
   mkfs.ext4 /dev/sda1
   
   # 1TB HDD (example: /dev/sdb)
   mkfs.ext4 /dev/sdb1
   
   # 8TB HDD (example: /dev/sdc)
   mkfs.ext4 /dev/sdc1
   ```

### Step 4: Mount Drives and Copy Configuration
1. **Create mount points:**
   ```bash
   mkdir -p /mnt/boot
   mkdir -p /mnt
   mkdir -p /mnt/fast
   mkdir -p /mnt/media
   mkdir -p /mnt/storage
   ```

2. **Mount drives:**
   ```bash
   mount /dev/nvme0n1p1 /mnt
   mount /dev/nvme0n1p2 /mnt/boot  # if separate boot partition
   ```

3. **Copy configuration files:**
   ```bash
   cp -r /path/to/your/config/* /mnt/etc/nixos/
   ```

### Step 5: Generate Hardware Configuration
1. **Generate hardware config:**
   ```bash
   nixos-generate-config --root /mnt
   ```

2. **Edit hardware-configuration.nix:**
   - Add your drive UUIDs
   - Configure mount points
   - Set up swap if needed

### Step 6: Customize Configuration
1. **Edit configuration.nix:**
   - Update timezone
   - Set hostname
   - Configure network settings

2. **Edit storage.nix:**
   - Add your drive UUIDs
   - Configure mount points

3. **Edit networking.nix:**
   - Set static IP if needed
   - Configure network interface names

### Step 7: Install System
1. **Test configuration:**
   ```bash
   nixos-install --root /mnt --no-bootloader
   ```

2. **Install bootloader:**
   ```bash
   nixos-install --root /mnt
   ```

3. **Reboot into new system:**
   ```bash
   reboot
   ```

## Post-Installation Configuration

### Step 1: First Boot
1. Boot into NixOS
2. Create user account
3. Set root password

### Step 2: Configure Storage
1. **Get drive UUIDs:**
   ```bash
   blkid
   lsblk -f
   ```

2. **Edit storage.nix with actual UUIDs:**
   ```nix
   fileSystems."/mnt/media" = {
     device = "/dev/disk/by-uuid/YOUR-ACTUAL-UUID";
     fsType = "ext4";
     options = [ "defaults" "noatime" ];
   };
   ```

3. **Apply configuration:**
   ```bash
   sudo nixos-rebuild switch
   ```

### Step 3: Configure Jellyfin
1. **Start Jellyfin service:**
   ```bash
   sudo systemctl enable jellyfin
   sudo systemctl start jellyfin
   ```

2. **Access web interface:**
   - Open browser to `http://localhost:8096`
   - Complete initial setup

3. **Configure media libraries:**
   - Add `/mnt/media` (8TB HDD)
   - Add `/mnt/fast/media` (2TB SSD)
   - Add `/mnt/storage` (1TB HDD)

### Step 4: Test Hardware
1. **Run hardware info script:**
   ```bash
   sudo /etc/local/hardware-info.sh
   ```

2. **Test GPU transcoding:**
   ```bash
   nvidia-smi
   nvtop
   ```

3. **Test storage performance:**
   ```bash
   sudo /etc/local/storage-monitor.sh
   ```

## Media Migration Process

### Step 1: Mount NTFS Drive
1. **Install NTFS tools:**
   ```bash
   sudo nixos-rebuild switch
   ```

2. **Mount NTFS drive:**
   ```bash
   sudo mkdir /mnt/ntfs
   sudo mount -t ntfs-3g /dev/sdX /mnt/ntfs
   ```

### Step 2: Plan Migration
1. **Analyze media structure:**
   ```bash
   du -sh /mnt/ntfs/*
   find /mnt/ntfs -type f -name "*.mkv" | wc -l
   ```

2. **Create migration plan:**
   - Organize by media type
   - Plan storage allocation
   - Estimate time requirements

### Step 3: Execute Migration
1. **Use rsync for safe transfer:**
   ```bash
   sudo rsync -av --progress /mnt/ntfs/Movies/ /mnt/media/Movies/
   sudo rsync -av --progress /mnt/ntfs/TV/ /mnt/media/TV/
   ```

2. **Verify transfers:**
   ```bash
   sudo rsync -av --dry-run /mnt/ntfs/Movies/ /mnt/media/Movies/
   ```

### Step 4: Update Jellyfin
1. **Refresh media libraries**
2. **Scan for new content**
3. **Verify metadata**

### Step 5: Reformat NTFS Drive
1. **Unmount NTFS drive:**
   ```bash
   sudo umount /mnt/ntfs
   ```

2. **Format to ext4:**
   ```bash
   sudo mkfs.ext4 /dev/sdX
   ```

3. **Add to storage configuration**
4. **Mount and test**

## Troubleshooting

### Common Issues
1. **Boot problems:**
   - Check bootloader configuration
   - Verify drive UUIDs
   - Check kernel parameters

2. **NVIDIA driver issues:**
   - Verify GPU detection
   - Check kernel modules
   - Test with nvidia-smi

3. **Storage mounting issues:**
   - Verify UUIDs
   - Check filesystem integrity
   - Test mount commands

4. **Jellyfin problems:**
   - Check service status
   - Verify port access
   - Check logs

### Useful Commands
```bash
# System status
systemctl status jellyfin
journalctl -u jellyfin -f

# Hardware info
lspci | grep -i nvidia
nvidia-smi
sensors

# Storage info
df -h
lsblk -f
blkid

# Network info
ip addr show
netstat -tlnp | grep :8096
```

## Security Considerations

### Firewall Configuration
- Only necessary ports open
- SSH key-based authentication
- Regular security updates

### User Management
- Separate user for Jellyfin
- Limited sudo access
- Regular password updates

### Backup Strategy
- Regular system backups
- Media file integrity checks
- Configuration backups

## Performance Optimization

### System Tuning
- CPU governor set to performance
- Memory optimization
- Storage I/O optimization

### Jellyfin Optimization
- Hardware transcoding enabled
- SSD cache usage
- Network optimization

### Monitoring
- Regular health checks
- Performance monitoring
- Resource usage tracking

## Next Steps

After successful installation:
1. Set up automated backups
2. Configure monitoring alerts
3. Test disaster recovery
4. Document configuration
5. Plan future upgrades

## Support Resources

- [NixOS Manual](https://nixos.org/manual/nixos/stable/)
- [NixOS Wiki](https://nixos.wiki/)
- [Jellyfin Documentation](https://jellyfin.org/docs/)
- [Community Forums](https://discourse.nixos.org/) 