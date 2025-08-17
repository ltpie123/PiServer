# NixOS Homelab Quick Reference

## Essential Commands

### System Management
```bash
# Rebuild system configuration
sudo nixos-rebuild switch

# Rebuild with dry-run
sudo nixos-rebuild build

# Update system
sudo nixos-rebuild switch --upgrade

# Check configuration
sudo nixos-rebuild dry-activate

# View system logs
journalctl -f
```

### Service Management
```bash
# Jellyfin service
sudo systemctl status jellyfin
sudo systemctl start jellyfin
sudo systemctl stop jellyfin
sudo systemctl restart jellyfin
sudo systemctl enable jellyfin

# View Jellyfin logs
journalctl -u jellyfin -f
```

### Storage Commands
```bash
# View disk usage
df -h
lsblk -f

# Get drive UUIDs
blkid
ls -la /dev/disk/by-uuid/

# Mount drives
sudo mount /dev/sdX /mnt/point

# Check filesystem
sudo fsck /dev/sdX

# SMART status
sudo smartctl -H /dev/sdX
```

### Network Commands
```bash
# Network status
ip addr show
ip route show

# Test connectivity
ping 1.1.1.1
nslookup google.com

# Port status
netstat -tlnp | grep :8096
ss -tlnp | grep :8096

# Network performance
iperf3 -c server_ip
speedtest-cli
```

### Hardware Monitoring
```bash
# GPU status
nvidia-smi
nvtop

# CPU info
lscpu
htop

# Memory usage
free -h
vmstat 1

# Temperature
sensors
```

## Configuration Files

### Main Configuration
- **`/etc/nixos/configuration.nix`** - Main system configuration
- **`/etc/nixos/hardware-configuration.nix`** - Hardware-specific settings
- **`/etc/nixos/storage.nix`** - Storage configuration
- **`/etc/nixos/jellyfin.nix`** - Jellyfin server settings
- **`/etc/nixos/desktop.nix`** - Desktop environment
- **`/etc/nixos/networking.nix`** - Network configuration

### Important Directories
- **`/mnt/media`** - 8TB HDD media storage
- **`/mnt/fast`** - 2TB SSD fast storage
- **`/mnt/storage`** - 1TB HDD additional storage
- **`/var/lib/jellyfin`** - Jellyfin data
- **`/var/log/jellyfin`** - Jellyfin logs

## Jellyfin Configuration

### Web Interface
- **URL**: `http://localhost:8096`
- **Default port**: 8096
- **HTTPS port**: 8920

### Media Libraries
```bash
# Add media directories
/mnt/media          # 8TB HDD - Movies, TV Shows
/mnt/fast/media     # 2TB SSD - Active content
/mnt/storage        # 1TB HDD - Additional media
```

### Transcoding Settings
- **Hardware**: NVIDIA NVENC
- **Cache**: `/mnt/fast/jellyfin/transcoding`
- **Max bitrate**: 100 Mbps
- **Threads**: 4

## Firewall Ports

### Open Ports
- **22** - SSH
- **80** - HTTP (nginx)
- **443** - HTTPS (nginx)
- **8096** - Jellyfin HTTP
- **8920** - Jellyfin HTTPS

### UDP Ports
- **1900** - UPnP
- **5353** - mDNS
- **7359** - Jellyfin discovery

## Monitoring Scripts

### System Health
```bash
# Hardware info
sudo /etc/local/hardware-info.sh

# Storage status
sudo /etc/local/storage-monitor.sh

# Network status
sudo /etc/local/network-monitor.sh

# Jellyfin status
sudo /etc/local/jellyfin-monitor.sh
```

## Troubleshooting

### Common Issues

#### Boot Problems
```bash
# Check bootloader
sudo bootctl status

# View boot logs
journalctl -b

# Check kernel parameters
cat /proc/cmdline
```

#### NVIDIA Issues
```bash
# Check GPU detection
lspci | grep -i nvidia

# Test driver
nvidia-smi

# Check kernel modules
lsmod | grep nvidia
```

#### Storage Issues
```bash
# Check mount status
mount | grep mnt

# Verify UUIDs
blkid

# Test mount
sudo mount -t ext4 /dev/sdX /mnt/test
```

#### Jellyfin Issues
```bash
# Check service
systemctl status jellyfin

# View logs
journalctl -u jellyfin -f

# Test port
curl http://localhost:8096

# Check permissions
ls -la /mnt/media/
```

## Performance Tuning

### System Optimization
```bash
# CPU governor
echo performance | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor

# Memory optimization
echo 10 | sudo tee /proc/sys/vm/swappiness

# Storage optimization
sudo fstrim -v /
```

### Jellyfin Optimization
- Use SSD for transcoding cache
- Enable hardware acceleration
- Optimize media library scanning
- Regular database maintenance

## Backup Commands

### Configuration Backup
```bash
# Backup NixOS config
sudo cp -r /etc/nixos /backup/nixos-$(date +%Y%m%d)

# Backup Jellyfin data
sudo rsync -av /var/lib/jellyfin /backup/jellyfin-$(date +%Y%m%d)
```

### Media Backup
```bash
# Backup media files
sudo rsync -av --delete /mnt/media /backup/media-$(date +%Y%m%d)

# Verify backup
sudo rsync -av --dry-run /mnt/media /backup/media-$(date +%Y%m%d)
```

## Maintenance

### Regular Tasks
```bash
# Weekly
sudo nixos-rebuild switch --upgrade
sudo fstrim -v /
sudo smartctl -t short /dev/sdX

# Monthly
sudo nix-collect-garbage -d
sudo systemctl restart jellyfin
```

### Log Rotation
```bash
# View log sizes
du -sh /var/log/*

# Clean old logs
sudo journalctl --vacuum-time=30d
```

## Emergency Recovery

### Safe Mode
```bash
# Boot to previous generation
sudo nixos-rebuild boot --rollback

# Emergency shell
sudo systemctl emergency
```

### Reset Configuration
```bash
# Reset to default
sudo mv /etc/nixos/configuration.nix /etc/nixos/configuration.nix.backup
sudo nixos-generate-config
```

## Support Commands

### System Information
```bash
# OS version
cat /etc/os-release

# NixOS version
nixos-version

# Hardware info
sudo dmidecode

# Kernel info
uname -a
```

### Network Diagnostics
```bash
# Interface status
ip link show

# Routing table
ip route show

# DNS resolution
cat /etc/resolv.conf

# Firewall status
sudo iptables -L
```

## Quick Fixes

### Reset Services
```bash
# Reset all services
sudo systemctl daemon-reload

# Reset specific service
sudo systemctl reset-failed jellyfin
```

### Clear Caches
```bash
# Clear Nix cache
sudo nix-collect-garbage -d

# Clear Jellyfin cache
sudo rm -rf /mnt/fast/jellyfin/cache/*
```

### Fix Permissions
```bash
# Fix Jellyfin permissions
sudo chown -R jellyfin:jellyfin /mnt/media
sudo chmod -R 755 /mnt/media
```

## Notes
- Always backup before major changes
- Test configurations in dry-run mode
- Monitor system resources during media migration
- Keep configuration files in version control
- Document any custom modifications 