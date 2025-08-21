{ config, pkgs, lib, ... }:

{
  # Security packages
  environment.systemPackages = with pkgs; [
    # Security tools
    fail2ban
    # rkhunter # Commented out - package doesn't exist
    # chkrootkit # Commented out - package doesn't exist
    
    # Network security
    nmap
    wireshark
    tcpdump
    
    # File integrity
    # aide # Commented out - package doesn't exist
    # tripwire # Commented out - package doesn't exist
    
    # Password tools
    pass
    pwgen
  ];

  # Security services
  services = {
    # Enable fail2ban for intrusion prevention
    fail2ban = {
      enable = true;
      maxretry = 3;
      bantime = "1h";
      # findtime = 600; # Commented out - option doesn't exist in this NixOS version
      
      jails = {
        ssh = ''
          enabled = true
          port = ssh
          filter = sshd
          logpath = /var/log/auth.log
          maxretry = 3
          bantime = 1h
        '';
        
        nginx = ''
          enabled = true
          port = http,https
          filter = nginx-http-auth
          logpath = /var/log/nginx/error.log
          maxretry = 3
          bantime = 1h
        '';
      };
    };
    
    # Enable audit daemon
    # auditd.enable = true; # Commented out - option doesn't exist in this NixOS version
  };

  # Security configuration
  security = {
    # Enable AppArmor
    apparmor.enable = true;
    
    # Enable audit
    # auditd.enable = true; # Commented out - option doesn't exist in this NixOS version
    
    # Network security policies
    polkit.enable = true;
    
    # PAM configuration
    pam = {
      sshAgentAuth.enable = true;
      enableOTPW = false;
      
      services = {
        sshd = {
          makeHomeDir = true;
          # forwardX11 = false; # Commented out - option doesn't exist in this NixOS version
        };
      };
    };
  };

  # Kernel security parameters
  boot.kernelParams = [
    # Security hardening
    "security=apparmor"
    "apparmor=1"
    "lsm=apparmor"
    
    # Memory protection
    "slab_nomerge"
    "slab_common_hardening=1"
    "slub_debug=FPZ"
    
    # Network security
    "net.core.bpf_jit_harden=2"
    "net.ipv4.conf.all.rp_filter=1"
    "net.ipv4.conf.default.rp_filter=1"
    "net.ipv4.conf.all.accept_redirects=0"
    "net.ipv4.conf.default.accept_redirects=0"
    "net.ipv4.conf.all.secure_redirects=0"
    "net.ipv4.conf.default.secure_redirects=0"
    "net.ipv4.conf.all.send_redirects=0"
    "net.ipv4.conf.default.send_redirects=0"
    
    # Process security
    "kernel.kptr_restrict=2"
    "kernel.yama.ptrace_scope=1"
    "kernel.dmesg_restrict=1"
    "kernel.unprivileged_bpf_disabled=1"
  ];

  # System hardening
  boot.blacklistedKernelModules = [
    # Disable potentially dangerous modules
    "dccp"
    "sctp"
    "rds"
    "tipc"
    "n-hdlc"
    "x25"
    "ax25"
    "netrom"
    "rose"
    "decnet"
    "cifs"
    "nfs"
    "nfsv3"
    "nfsv4"
    "gfs2"
  ];

  # File system security
  fileSystems = {
    # Mount /tmp as tmpfs for security
    "/tmp" = {
      device = "tmpfs";
      fsType = "tmpfs";
      options = [ "defaults" "noexec" "nosuid" "nodev" "size=2G" ];
    };
    
    # Mount /var/tmp as tmpfs
    "/var/tmp" = {
      device = "tmpfs";
      fsType = "tmpfs";
      options = [ "defaults" "noexec" "nosuid" "nodev" "size=2G" ];
    };
  };

  # Security monitoring script
  environment.etc."local/security-check.sh" = {
    text = ''
      #!/bin/bash
      echo "=== Security Status Check ==="
      echo "Date: $(date)"
      echo ""
      
      echo "=== Failed Login Attempts ==="
      journalctl -u ssh | grep "Failed password" | tail -10
      echo ""
      
      echo "=== Active SSH Connections ==="
      ss -tuln | grep :22
      echo ""
      
      echo "=== Failed Services ==="
      systemctl --failed
      echo ""
      
      echo "=== Recent Security Events ==="
      journalctl -p 3 --since "1 hour ago" --no-pager
      echo ""
      
      echo "=== File System Security ==="
      mount | grep -E "(tmpfs|noexec|nosuid)"
      echo ""
      
      echo "=== Kernel Security ==="
      cat /proc/cmdline | grep -o "security=[^ ]*" || echo "No security modules loaded"
      echo ""
      
      echo "=== Network Security ==="
      sysctl net.ipv4.conf.all.rp_filter
      sysctl net.core.bpf_jit_harden
      echo ""
    '';
    mode = "0755";
  };

  # Security audit script
  environment.etc."local/security-audit.sh" = {
    text = ''
      #!/bin/bash
      echo "=== Security Audit ==="
      echo "Date: $(date)"
      echo ""
      
      echo "=== User Account Security ==="
      echo "Users with shell access:"
      cat /etc/passwd | grep -E ":/bin/(bash|zsh|fish)" | cut -d: -f1
      echo ""
      
      echo "=== Sudo Access ==="
      echo "Users with sudo access:"
      grep -E "^[^#].*NOPASSWD" /etc/sudoers /etc/sudoers.d/* 2>/dev/null || echo "No NOPASSWD sudoers found"
      echo ""
      
      echo "=== Open Ports ==="
      echo "Listening ports:"
      ss -tuln
      echo ""
      
      echo "=== File Permissions ==="
      echo "Checking critical file permissions..."
      ls -la /etc/passwd /etc/shadow /etc/sudoers 2>/dev/null
      echo ""
      
      echo "=== Cron Jobs ==="
      echo "System cron jobs:"
      ls -la /etc/cron.* 2>/dev/null || echo "No cron directories found"
      echo ""
      
      echo "=== Audit complete ==="
    '';
    mode = "0755";
  };

  # Automated security updates
  systemd.services = {
    "security-updates" = {
      description = "Security updates check";
      wantedBy = [ "timers.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "/run/current-system/sw/bin/nixos-rebuild switch --upgrade";
        User = "root";
      };
    };
  };

  systemd.timers."security-updates" = {
    description = "Daily security updates check";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
    };
  };
} 