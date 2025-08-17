# NixOS Homelab Configuration

A modular, production-ready NixOS configuration for a homelab media server with desktop environment, built using Nix flakes.

## 🏗️ Architecture

This configuration is organized into logical modules that can be enabled/disabled independently:

```
├── flake.nix                    # Main flake configuration
├── hardware-configuration.nix   # Hardware-specific settings
├── modules/                     # Configuration modules
│   ├── base.nix                # Core system configuration
│   ├── hardware.nix            # AMD CPU + NVIDIA GPU setup
│   ├── desktop.nix             # KDE Plasma desktop environment
│   ├── storage.nix             # Multi-drive storage management
│   ├── networking.nix          # Network configuration & firewall
│   ├── services/               # Service modules
│   │   └── jellyfin.nix       # Jellyfin media server
│   ├── monitoring.nix          # System monitoring & maintenance
│   ├── security.nix            # Security hardening & fail2ban
│   └── users.nix               # User management & permissions
└── docs/                       # Documentation
    ├── INSTALLATION_GUIDE.md   # Step-by-step installation
    └── QUICK_REFERENCE.md      # Command reference
```

## 🚀 Features

### **Core System**
- **NixOS 23.11** with flakes support
- **AMD CPU optimization** with performance tuning
- **NVIDIA GPU drivers** with CUDA support
- **Hardware monitoring** (SMART, sensors, GPU)

### **Desktop Environment**
- **KDE Plasma** with essential applications
- **Fish shell** with Oh My Fish theme
- **Development tools** (git, vim, development packages)

### **Media Server**
- **Jellyfin** with NVIDIA hardware transcoding
- **Multi-drive storage** (M.2, SSD, HDDs)
- **NTFS support** for media migration
- **Performance optimization** for streaming

### **Storage Management**
- **8TB HDD** - Primary media storage
- **2TB SSD** - Fast media & transcoding cache
- **1TB HDD** - Additional storage & backups
- **NTFS drive** - Temporary media access (will be reformatted)

### **Network & Security**
- **Firewall configuration** with Jellyfin ports
- **SSH key-based authentication**
- **Fail2ban** intrusion prevention
- **AppArmor** security profiles
- **Network optimization** for media streaming

### **Monitoring & Maintenance**
- **Automated health checks** and alerts
- **Performance monitoring** scripts
- **Automated maintenance** tasks
- **Backup management** tools

## 📋 Requirements

### **Hardware**
- **CPU**: AMD (multi-core recommended)
- **GPU**: NVIDIA (for hardware transcoding)
- **RAM**: 8GB minimum, 16GB+ recommended
- **Storage**: M.2 + 2TB SSD + 1TB HDD + 8TB HDD + NTFS drive
- **Network**: Gigabit Ethernet

### **Software**
- **NixOS** (existing installation)
- **Git** for configuration management
- **Network access** for package downloads

## 🛠️ Installation

### **For Existing NixOS Systems**

1. **Clone the configuration:**
   ```bash
   git clone <your-repo> /etc/nixos/homelab
   cd /etc/nixos/homelab
   ```

2. **Customize configuration:**
   - Edit `modules/storage.nix` with your drive UUIDs
   - Edit `modules/networking.nix` for your network setup
   - Edit `modules/users.nix` with your SSH keys

3. **Apply configuration:**
   ```bash
   sudo nixos-rebuild switch
   ```

### **For New Installations**

Follow the detailed guide in `docs/INSTALLATION_GUIDE.md`

## ⚙️ Configuration

### **Storage Setup**

1. **Get drive UUIDs:**
   ```bash
   sudo /etc/local/storage-setup.sh
   ```

2. **Edit storage configuration:**
   ```bash
   sudo nano modules/storage.nix
   ```

3. **Apply changes:**
   ```bash
   sudo nixos-rebuild switch
   ```

### **Network Configuration**

1. **Check current network:**
   ```bash
   sudo /etc/local/network-setup.sh
   ```

2. **Edit network configuration:**
   ```bash
   sudo nano modules/networking.nix
   ```

3. **Apply changes:**
   ```bash
   sudo nixos-rebuild switch
   ```

### **Jellyfin Setup**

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

## 🔧 Management

### **System Commands**

```bash
# Rebuild configuration
sudo nixos-rebuild switch

# Update system
sudo nixos-rebuild switch --upgrade

# Check configuration
sudo nixos-rebuild dry-activate

# Rollback if needed
sudo nixos-rebuild boot --rollback
```

### **Monitoring Scripts**

```bash
# System health
sudo /etc/local/system-monitor.sh

# Hardware status
sudo /etc/local/hardware-info.sh

# Storage health
sudo /etc/local/storage-monitor.sh

# Network status
sudo /etc/local/network-monitor.sh

# Jellyfin status
sudo /etc/local/jellyfin-monitor.sh

# Security check
sudo /etc/local/security-check.sh

# User activity
sudo /etc/local/user-monitor.sh
```

### **Maintenance Tasks**

```bash
# Weekly maintenance
sudo /etc/local/maintenance.sh

# Performance testing
sudo /etc/local/performance-test.sh

# User backup
sudo /etc/local/user-backup.sh

# Health alerts
sudo /etc/local/health-alerts.sh
```

## 📁 Storage Layout

### **Drive Configuration**
- **M.2**: OS, applications, system files
- **2TB SSD**: Active media, transcoding cache, metadata
- **1TB HDD**: Additional media, backups
- **8TB HDD**: Primary media library, bulk storage
- **NTFS Drive**: Temporary media access (will be reformatted to Linux)

### **Mount Points**
- `/mnt/media` - 8TB HDD media storage
- `/mnt/fast` - 2TB SSD fast storage
- `/mnt/storage` - 1TB HDD additional storage
- `/var/lib/jellyfin` - Jellyfin data
- `/mnt/fast/jellyfin` - Jellyfin cache & transcoding

## 🔒 Security Features

### **Network Security**
- **Firewall** with minimal open ports
- **Fail2ban** for intrusion prevention
- **SSH key-based** authentication only
- **No root login** allowed

### **System Security**
- **AppArmor** security profiles
- **Kernel hardening** parameters
- **Secure mount options** for temp directories
- **Regular security updates**

### **User Security**
- **Separate user accounts** for different purposes
- **Limited sudo access** based on role
- **Secure shell configurations**
- **Activity monitoring**

## 📊 Performance Optimization

### **System Tuning**
- **CPU governor** set to performance
- **Memory optimization** for media workloads
- **Storage I/O optimization** with deadline scheduler
- **Network optimization** with BBR congestion control

### **Jellyfin Optimization**
- **Hardware transcoding** with NVIDIA NVENC
- **SSD caching** for transcoding and metadata
- **Optimized file descriptors** and process limits
- **Memory management** for streaming workloads

## 🚨 Troubleshooting

### **Common Issues**

#### **Boot Problems**
```bash
# Check bootloader
sudo bootctl status

# View boot logs
journalctl -b

# Check kernel parameters
cat /proc/cmdline
```

#### **NVIDIA Issues**
```bash
# Check GPU detection
lspci | grep -i nvidia

# Test driver
nvidia-smi

# Check kernel modules
lsmod | grep nvidia
```

#### **Storage Issues**
```bash
# Check mount status
mount | grep mnt

# Verify UUIDs
blkid

# Test mount
sudo mount -t ext4 /dev/sdX /mnt/test
```

#### **Jellyfin Issues**
```bash
# Check service
systemctl status jellyfin

# View logs
journalctl -u jellyfin -f

# Test port
curl http://localhost:8096
```

### **Recovery Commands**

```bash
# Emergency rollback
sudo nixos-rebuild boot --rollback

# Emergency shell
sudo systemctl emergency

# Reset configuration
sudo mv /etc/nixos/configuration.nix /etc/nixos/configuration.nix.backup
sudo nixos-generate-config
```

## 📚 Documentation

- **`docs/INSTALLATION_GUIDE.md`** - Complete installation guide
- **`docs/QUICK_REFERENCE.md`** - Command reference and troubleshooting
- **Inline comments** in all configuration files
- **Helper scripts** with usage instructions

## 🤝 Contributing

### **Module Development**
1. **Create new module** in `modules/` directory
2. **Add to flake.nix** imports list
3. **Document configuration** options
4. **Test thoroughly** before committing

### **Configuration Updates**
1. **Test changes** with `nixos-rebuild build`
2. **Apply incrementally** to avoid breaking changes
3. **Document modifications** in commit messages
4. **Backup configuration** before major changes

## 📞 Support

### **Resources**
- [NixOS Manual](https://nixos.org/manual/nixos/stable/)
- [NixOS Wiki](https://nixos.wiki/)
- [Jellyfin Documentation](https://jellyfin.org/docs/)
- [Community Forums](https://discourse.nixos.org/)

### **Getting Help**
1. **Check monitoring scripts** for system status
2. **Review logs** with `journalctl`
3. **Test configuration** with dry-run mode
4. **Search existing issues** in community forums

## 📝 License

This configuration is provided as-is for educational and personal use. Modify and adapt as needed for your specific requirements.

## 🔄 Updates

### **Regular Maintenance**
- **Weekly**: System updates and health checks
- **Monthly**: Configuration review and optimization
- **Quarterly**: Security audit and hardening review

### **Version Updates**
- **NixOS**: Follow stable channel updates
- **Jellyfin**: Update with system packages
- **Kernel**: Update with system updates
- **Security**: Monitor security advisories

---

**Happy Homelabbing! 🏠🎬** 