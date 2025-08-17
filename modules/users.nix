{ config, pkgs, lib, ... }:

{
  # User management
  users = {
    # Define users
    users = {
      # Homelab admin user
      homelab = {
        isNormalUser = true;
        description = "Homelab Administrator";
        extraGroups = [ "wheel" "networkmanager" "video" "audio" "storage" "docker" ];
        shell = pkgs.fish;
        openssh.authorizedKeys.keys = [
          # Add your SSH public key here
          # "ssh-rsa YOUR_PUBLIC_KEY_HERE"
        ];
      };
      
      # Jellyfin service user
      jellyfin = {
        isNormalUser = false;
        isSystemUser = true;
        description = "Jellyfin Media Server";
        group = "jellyfin";
        extraGroups = [ "video" "audio" "storage" ];
        home = "/var/lib/jellyfin";
        createHome = true;
        shell = pkgs.bash;
      };
      
      # Media management user
      media = {
        isNormalUser = true;
        description = "Media Management User";
        extraGroups = [ "storage" "video" "audio" ];
        shell = pkgs.bash;
        openssh.authorizedKeys.keys = [
          # Add media user SSH key here
          # "ssh-rsa MEDIA_USER_PUBLIC_KEY_HERE"
        ];
      };
    };
    
    # Define groups
    groups = {
      jellyfin = {};
      media = {};
      storage = {};
    };
  };

  # User packages
  environment.systemPackages = with pkgs; [
    # Shells
    fish
    bash
    zsh
    
    # User tools
    sudo
    htop
    neofetch
    
    # File management
    ranger
    mc
    vifm
    
    # Text editors
    vim
    nano
    micro
    
    # Development tools
    git
    curl
    wget
  ];

  # Sudo configuration
  security.sudo = {
    enable = true;
    extraRules = [
      {
        users = [ "homelab" ];
        commands = [
          {
            command = "ALL";
            options = [ "NOPASSWD" ];
          }
        ];
      }
      {
        users = [ "media" ];
        commands = [
          {
            command = "/run/current-system/sw/bin/systemctl";
            options = [ "NOPASSWD" ];
          }
          {
            command = "/run/current-system/sw/bin/nixos-rebuild";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };

  # User environment configuration
  environment.shells = with pkgs; [ bash fish zsh ];

  # Fish shell configuration for homelab user
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      # Fish shell configuration
      set -g theme_display_git yes
      set -g theme_display_git_dirty yes
      set -g theme_display_git_untracked yes
      set -g theme_display_git_ahead_verbose yes
      set -g theme_display_git_dirty_verbose yes
      set -g theme_display_git_stashed_verbose yes
      set -g theme_display_git_default_branch yes
      set -g theme_git_default_branches main master
      set -g theme_git_worktree_support yes
      set -g theme_use_abbreviated_branch_name yes
      set -g theme_display_vagrant yes
      set -g theme_display_docker_machine yes
      set -g theme_display_k8s_context yes
      set -g theme_display_hg yes
      set -g theme_display_virtualenv yes
      set -g theme_display_ruby yes
      set -g theme_display_node yes
      set -g theme_display_user ssh
      set -g theme_display_hostname ssh
      set -g theme_display_vi yes
      set -g theme_display_date yes
      set -g theme_display_cmd_duration yes
      set -g theme_title_display_process yes
      set -g theme_title_display_path yes
      set -g theme_title_display_user yes
      set -g theme_title_use_abbreviated_path yes
      set -g theme_date_format "+%H:%M"
      set -g theme_avoid_ambiguous_glyphs yes
      set -g theme_powerline_fonts no
      set -g theme_nerd_fonts yes
      set -g theme_show_help yes
      set -g theme_show_exit_code yes
      set -g fish_prompt_pwd_dir_length 0
      set -g theme_project_dir_length 1
      set -g theme_newline_cursor yes
      set -g theme_newline_prompt '$ '
    '';
  };

  # User setup scripts
  environment.etc."local/user-setup.sh" = {
    text = ''
      #!/bin/bash
      echo "=== User Setup Helper ==="
      echo ""
      
      echo "Available users:"
      echo "- homelab: Administrator with sudo access"
      echo "- jellyfin: Media server service user"
      echo "- media: Media management user"
      echo ""
      
      echo "To add SSH keys:"
      echo "1. Edit modules/users.nix"
      echo "2. Add your public key to openssh.authorizedKeys.keys"
      echo "3. Run: sudo nixos-rebuild switch"
      echo ""
      
      echo "To change user passwords:"
      echo "sudo passwd username"
      echo ""
      
      echo "To switch to fish shell:"
      echo "chsh -s /run/current-system/sw/bin/fish"
      echo ""
      
      echo "To manage user groups:"
      echo "sudo usermod -a -G groupname username"
    '';
    mode = "0755";
  };

  # User monitoring script
  environment.etc."local/user-monitor.sh" = {
    text = ''
      #!/bin/bash
      echo "=== User Activity Monitor ==="
      echo "Date: $(date)"
      echo ""
      
      echo "=== Active Users ==="
      who
      echo ""
      
      echo "=== Recent Logins ==="
      last | head -10
      echo ""
      
      echo "=== Failed Login Attempts ==="
      journalctl -u ssh | grep "Failed password" | tail -10
      echo ""
      
      echo "=== User Groups ==="
      for user in homelab media; do
        if id "\$user" &>/dev/null; then
          echo "\$user: \$(id "\$user")"
        fi
      done
      echo ""
      
      echo "=== Sudo Usage ==="
      journalctl | grep "sudo:" | tail -10
      echo ""
      
      echo "=== User Home Directories ==="
      ls -la /home/
      echo ""
    '';
    mode = "0755";
  };

  # User backup script
  environment.etc."local/user-backup.sh" = {
    text = ''
      #!/bin/bash
      echo "=== User Data Backup ==="
      echo "Date: $(date)"
      echo ""
      
      BACKUP_DIR="/mnt/storage/backups/users"
      mkdir -p "\$BACKUP_DIR"
      
      echo "Backing up user home directories..."
      echo "Backing up homelab user..."
      if [ -d "/home/homelab" ]; then
        tar -czf "\$BACKUP_DIR/homelab_\$(date +%Y%m%d_%H%M%S).tar.gz" -C /home homelab
      fi
      
      echo "Backing up media user..."
      if [ -d "/home/media" ]; then
        tar -czf "\$BACKUP_DIR/media_\$(date +%Y%m%d_%H%M%S).tar.gz" -C /home media
      fi
      
      echo "Backing up Jellyfin data..."
      if [ -d "/var/lib/jellyfin" ]; then
        tar -czf "\$BACKUP_DIR/jellyfin_\$(date +%Y%m%d_%H%M%S).tar.gz" -C /var/lib jellyfin
      fi
      
      echo "Cleaning old backups (keeping last 7 days)..."
      find "\$BACKUP_DIR" -name "*.tar.gz" -mtime +7 -delete
      
      echo "Backup complete. Files saved to: \$BACKUP_DIR"
    '';
    mode = "0755";
  };
} 