{ config, pkgs, lib, ... }:

{
  # Monitoring and maintenance packages
  environment.systemPackages = with pkgs; [
    # System monitoring
    htop
    iotop
    nethogs
    bmon
    
    # Performance testing
    stress-ng
    fio
    iperf3
    
    # Log analysis
    # logwatch # Commented out - package doesn't exist
    logrotate
    
    # System information
    neofetch
    inxi
    hwinfo
  ];

  # System monitoring services
  services = {
    # Enable log rotation
    logrotate.enable = true;
    
    # Enable system monitoring
    prometheus = {
      enable = false; # Enable if you want metrics collection
      exporters = {
        node = {
          enable = false;
          enabledCollectors = [ "cpu" "diskstats" "filesystem" "loadavg" "meminfo" "netdev" "netstat" "textfile" "time" "vmstat" ];
        };
      };
    };
  };

  # System monitoring scripts
  environment.etc."local/system-monitor.sh" = {
    text = ''
      #!/bin/bash
      echo "=== System Health Check ==="
      echo "Date: $(date)"
      echo ""
      
      echo "=== System Load ==="
      uptime
      echo ""
      
      echo "=== Memory Usage ==="
      free -h
      echo ""
      
      echo "=== Disk Usage ==="
      df -h
      echo ""
      
      echo "=== CPU Usage ==="
      top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1
      echo ""
      
      echo "=== Active Services ==="
      systemctl --failed
      echo ""
      
      echo "=== Recent Logs ==="
      journalctl -p 3 --since "1 hour ago" --no-pager
      echo ""
      
      echo "=== Network Status ==="
      ss -tuln | grep LISTEN
      echo ""
      
      echo "=== Temperature ==="
      sensors 2>/dev/null | grep -E "(temp|fan)" || echo "Sensors not available"
      echo ""
    '';
    mode = "0755";
  };

  # Performance monitoring script
  environment.etc."local/performance-test.sh" = {
    text = ''
      #!/bin/bash
      echo "=== Performance Test Suite ==="
      echo "Date: $(date)"
      echo ""
      
      echo "=== CPU Performance ==="
      echo "Running CPU stress test for 10 seconds..."
      timeout 10 stress-ng --cpu 4 --timeout 10 --metrics 2>/dev/null || echo "stress-ng not available"
      echo ""
      
      echo "=== Memory Performance ==="
      echo "Testing memory bandwidth..."
      dd if=/dev/zero of=/tmp/test bs=1M count=1000 2>/dev/null
      dd if=/tmp/test of=/dev/null bs=1M count=1000 2>/dev/null
      rm /tmp/test
      echo ""
      
      echo "=== Storage Performance ==="
      echo "Testing storage I/O..."
      dd if=/dev/zero of=/tmp/test bs=1M count=100 2>/dev/null
      dd if=/tmp/test of=/dev/null bs=1M count=100 2>/dev/null
      rm /tmp/test
      echo ""
      
      echo "=== Network Performance ==="
      echo "Testing network connectivity..."
      ping -c 3 1.1.1.1
      echo ""
    '';
    mode = "0755";
  };

  # Maintenance script
  environment.etc."local/maintenance.sh" = {
    text = ''
      #!/bin/bash
      echo "=== System Maintenance ==="
      echo "Date: $(date)"
      echo ""
      
      echo "=== Cleaning package cache ==="
      sudo nix-collect-garbage -d
      echo ""
      
      echo "=== Updating system ==="
      sudo nixos-rebuild switch --upgrade
      echo ""
      
      echo "=== Checking disk health ==="
      for device in /dev/sd[a-z]; do
        if [ -b "\$device" ]; then
          echo "Checking \$device..."
          sudo smartctl -H "\$device" 2>/dev/null | grep "SMART overall-health" || echo "SMART not available"
        fi
      done
      echo ""
      
      echo "=== Checking filesystem integrity ==="
      sudo fstrim -v /
      echo ""
      
      echo "=== Rotating logs ==="
      sudo journalctl --vacuum-time=30d
      echo ""
      
      echo "=== Maintenance complete ==="
    '';
    mode = "0755";
  };

  # Automated maintenance
  systemd.services = {
    "weekly-maintenance" = {
      description = "Weekly system maintenance";
      wantedBy = [ "timers.target" ];
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "/etc/local/maintenance.sh";
        User = "root";
      };
    };
  };

  systemd.timers."weekly-maintenance" = {
    description = "Weekly system maintenance timer";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "weekly";
      Persistent = true;
    };
  };

  # Log monitoring
  services.journald.extraConfig = ''
    SystemMaxUse=1G
    MaxRetentionSec=1month
  '';

  # System health alerts
  environment.etc."local/health-alerts.sh" = {
    text = ''
      #!/bin/bash
      echo "=== System Health Alerts ==="
      echo "Date: $(date)"
      echo ""
      
      # Check disk usage
      df -h | awk '$5 > 90 {print "WARNING: Disk usage > 90%: " $0}'
      
      # Check memory usage
      free | awk 'NR==2{if ($3/$2 > 0.9) print "WARNING: Memory usage > 90%"}'
      
      # Check failed services
      if systemctl --failed | grep -q "failed"; then
        echo "WARNING: Failed services detected:"
        systemctl --failed
      fi
      
      # Check high load
      load=$(uptime | awk -F'load average:' '{print $2}' | awk '{print $1}' | sed 's/,//')
      if (( \$(echo "\$load > 2.0" | bc -l) )); then
        echo "WARNING: High system load: \$load"
      fi
      
      echo "=== Health check complete ==="
    '';
    mode = "0755";
  };
} 