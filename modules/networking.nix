{ config, pkgs, lib, ... }:

{
  # Network configuration
  networking = {
    # Enable network manager
    networkmanager.enable = true;
    
    # Enable wireless if needed
    wireless.enable = false;
    
    # Firewall configuration
    firewall = {
      enable = true;
      
      # Allow SSH
      allowedTCPPorts = [
        22    # SSH
        8096  # Jellyfin HTTP
        8920  # Jellyfin HTTPS
        80    # HTTP (for nginx)
        443   # HTTPS (for nginx)
      ];
      
      # Allow Jellyfin discovery
      allowedUDPPorts = [
        1900  # UPnP
        7359  # Jellyfin discovery
        5353  # mDNS
      ];
      
      # Allow trusted interfaces
      trustedInterfaces = [ "lo" ];
      
      # Allow established connections
      allowPing = true;
      
      # Log dropped packets
      logRefusedConnections = true;
    };
    
    # Network optimization
    # tcpCongestionControl = "bbr"; # Commented out - option doesn't exist in this NixOS version
    
    # Enable IPv6
    enableIPv6 = true;
    
    # DNS configuration
    nameservers = [
      "1.1.1.1"    # Cloudflare
      "8.8.8.8"    # Google
      "1.0.0.1"    # Cloudflare secondary
    ];
    
    # Network interfaces (configure after installation)
    # interfaces.eth0 = {
    #   useDHCP = false;
    #   ipv4.addresses = [{
    #     address = "192.168.1.100";
    #     prefixLength = 24;
    #   }];
    # };
    # 
    # defaultGateway = "192.168.1.1";
  };

  # Network packages
  environment.systemPackages = with pkgs; [
    # Network tools
    iperf3
    speedtest-cli
    nmap
    netcat
    tcpdump
    wireshark
    
    # Network monitoring
    iftop
    nethogs
    bmon
    
    # DNS tools
    dig
    # nslookup # Commented out - package doesn't exist
    
    # Network configuration
    networkmanager
    networkmanagerapplet
  ];

  # Network services
  services = {
    # Enable SSH
    openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        PubkeyAuthentication = true;
        X11Forwarding = true;
        AllowTcpForwarding = true;
        GatewayPorts = "clientspecified";
        ClientAliveInterval = 60;
        ClientAliveCountMax = 3;
      };
      
      # SSH keys (add your public key here)
      # authorizedKeys = {
      #   "yourusername" = [
      #     "ssh-rsa YOUR_PUBLIC_KEY_HERE"
      #   ];
      # };
    };
    
    # Enable mDNS for local network discovery
    avahi = {
      enable = true;
      # nssmdns4 = true; # Commented out - option doesn't exist in this NixOS version
      publish = {
        enable = true;
        userServices = true;
        workstation = true;
      };
    };
    
    # Enable NTP for time synchronization
    timesyncd.enable = true;
    
    # Enable CUPS for printing
    printing.enable = true;
  };

  # Network optimization
  boot.kernelParams = [
    # Network optimization
    "net.core.rmem_max=16777216"
    "net.core.wmem_max=16777216"
    "net.core.rmem_default=262144"
    "net.core.wmem_default=262144"
    "net.core.netdev_max_backlog=5000"
    "net.ipv4.tcp_rmem=4096,87380,16777216"
    "net.ipv4.tcp_wmem=4096,65536,16777216"
    "net.ipv4.tcp_congestion_control=bbr"
    "net.ipv4.tcp_slow_start_after_idle=0"
    "net.ipv4.tcp_tw_reuse=1"
    "net.ipv4.ip_local_port_range=1024,65535"
  ];

  # Network monitoring script
  environment.etc."local/network-monitor.sh" = {
    text = ''
      #!/bin/bash
      echo "=== Network Status Check ==="
      echo "Date: $(date)"
      echo ""
      
      echo "=== Network Interfaces ==="
      ip addr show
      echo ""
      
      echo "=== Routing Table ==="
      ip route show
      echo ""
      
      echo "=== Network Connections ==="
      netstat -tuln
      echo ""
      
      echo "=== Jellyfin Port Status ==="
      netstat -tlnp | grep :8096
      echo ""
      
      echo "=== Network Performance ==="
      ping -c 3 1.1.1.1
      echo ""
      
      echo "=== DNS Resolution ==="
      nslookup google.com
      echo ""
      
      echo "=== Firewall Status ==="
      systemctl status firewalld --no-pager -l 2>/dev/null || echo "Firewalld not running"
      echo ""
      
      echo "=== Network Usage ==="
      iftop -t -s 5 2>/dev/null || echo "iftop not available"
    '';
    mode = "0755";
  };

  # Network configuration script
  environment.etc."local/network-setup.sh" = {
    text = ''
      #!/bin/bash
      echo "=== Network Setup Helper ==="
      echo ""
      
      echo "Current network interfaces:"
      ip addr show
      echo ""
      
      echo "Current routing:"
      ip route show
      echo ""
      
      echo "To configure static IP:"
      echo "1. Edit modules/networking.nix"
      echo "2. Uncomment and configure interface settings"
      echo "3. Run: sudo nixos-rebuild switch"
      echo ""
      
      echo "To add SSH keys:"
      echo "1. Edit modules/networking.nix"
      echo "2. Add your public key to authorizedKeys"
      echo "3. Run: sudo nixos-rebuild switch"
    '';
    mode = "0755";
  };
} 