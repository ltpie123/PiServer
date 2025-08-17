# NixOS Homelab Build Plan

## System Overview
- **Architecture**: AMD CPU with NVIDIA GPU
- **Primary Purpose**: Jellyfin Media Server
- **Secondary Purpose**: Desktop workstation for convenience
- **Storage**: M.2 drive (OS) + 2TB SSD + 1TB HDD + 8TB HDD + Windows NTFS drive (temporary for media migration)
- **Long-term Storage**: All drives will be Linux-formatted for optimal performance and reliability

## Core Requirements

### 1. Base System
- [ ] NixOS installation with AMD CPU support
- [ ] NVIDIA GPU drivers and CUDA support
- [ ] Desktop environment (KDE Plasma or GNOME recommended)
- [ ] System updates and security patches

### 2. Jellyfin Media Server
- [ ] Jellyfin server installation and configuration
- [ ] Media library setup and scanning
- [ ] Transcoding support (hardware acceleration with NVIDIA)
- [ ] Web interface configuration
- [ ] User management and access control
- [ ] Media metadata management

### 3. Storage Management
- [ ] NTFS tools for reading Windows-formatted drive (temporary)
- [ ] M.2 drive setup for OS and applications
- [ ] 2TB SSD configuration (fast storage for active media)
- [ ] 1TB HDD setup (additional storage)
- [ ] 8TB HDD configuration (primary media storage)
- [ ] Media file migration from NTFS to Linux drives
- [ ] **Long-term**: Reformat NTFS drive to Linux filesystem
- [ ] RAID or backup strategy (if desired)
- [ ] Storage monitoring and health checks

### 4. Network Configuration
- [ ] Static IP assignment for server stability
- [ ] Port forwarding for Jellyfin (8096)
- [ ] Firewall configuration
- [ ] Network share setup (SMB/NFS) if needed

### 5. Performance Optimization
- [ ] GPU transcoding configuration
- [ ] Memory and CPU optimization
- [ ] Storage I/O optimization
- [ ] Network bandwidth monitoring

## Implementation Phases

### Phase 1: Base System Setup
1. Create NixOS configuration
2. Install base system with desktop environment
3. Configure NVIDIA drivers
4. Set up basic networking

### Phase 2: Storage Configuration
1. Install NTFS tools (temporary requirement)
2. Configure M.2 drive for OS and applications
3. Set up 2TB SSD for fast media access
4. Configure 1TB HDD for additional storage
5. Set up 8TB HDD as primary media storage
6. Mount NTFS drive for media access
7. Test read/write operations
8. **Future**: Reformat NTFS drive to Linux filesystem

### Phase 3: Jellyfin Installation
1. Install Jellyfin server
2. Configure media libraries
3. Set up transcoding
4. Test media playback

### Phase 4: Media Migration
1. Plan migration strategy
2. Execute media file transfer
3. Verify file integrity
4. Update Jellyfin libraries
5. **Future**: Reformat NTFS drive to Linux filesystem

### Phase 5: Optimization & Testing
1. Performance tuning
2. Security hardening
3. Backup configuration
4. Documentation

## Technical Specifications

### Hardware Requirements
- **CPU**: AMD (multi-core recommended for transcoding)
- **GPU**: NVIDIA (for hardware transcoding)
- **RAM**: Minimum 8GB, 16GB+ recommended
- **Storage**: 
  - M.2 drive (OS and applications)
  - 2TB SSD (fast media storage)
  - 1TB HDD (additional storage)
  - 8TB HDD (primary media storage)
  - NTFS media drive (temporary, will be reformatted to Linux)
- **Future Storage**: NTFS drive reformatted to Linux filesystem
- **Network**: Gigabit Ethernet recommended

### Software Stack
- **OS**: NixOS (latest stable)
- **Desktop**: KDE Plasma or GNOME
- **Media Server**: Jellyfin
- **File System**: ext4 for Linux drives, NTFS-3G (temporary for Windows drive)
- **Transcoding**: NVIDIA NVENC

### Network Ports
- **Jellyfin**: 8096 (HTTP), 8920 (HTTPS)
- **SSH**: 22 (if remote access needed)
- **SMB**: 445 (if file sharing needed)

## Risk Mitigation
- [ ] Backup existing media before migration
- [ ] Test configuration in VM first
- [ ] Document all configuration changes
- [ ] Plan rollback procedures
- [ ] Monitor system resources during migration
- [ ] **Future**: Plan NTFS drive reformatting to avoid long-term NTFS dependency

## Success Criteria
- [ ] Jellyfin server accessible via web interface
- [ ] Media files successfully migrated to Linux drive
- [ ] Hardware transcoding working with NVIDIA GPU
- [ ] Desktop environment functional and responsive
- [ ] System stable under media server load
- [ ] All media accessible and playable
- [ ] **Future**: All storage on Linux-formatted drives for optimal performance

## Long-term Storage Strategy
- **Phase 1**: Use NTFS drive for media access during migration
- **Phase 2**: Migrate all media to Linux-formatted drives
- **Phase 3**: Reformat NTFS drive to Linux filesystem
- **Benefits**: Better performance, reliability, and native Linux tooling

## Storage Layout Recommendations
- **M.2**: OS, applications, and system files
- **2TB SSD**: Active media files, transcoding cache, metadata
- **1TB HDD**: Additional media storage, backups
- **8TB HDD**: Primary media library, bulk storage
- **Future**: NTFS drive reformatted to Linux for additional storage/redundancy

## Next Steps
1. Review and approve this plan
2. Gather hardware specifications
3. Prepare installation media
4. Begin Phase 1 implementation 