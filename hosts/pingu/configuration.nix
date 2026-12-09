# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: {
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 8;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "pingu"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  # tailscaled owns this interface.
  networking.networkmanager.unmanaged = ["interface-name:tailscale0"];

  # Headscale login server: https://headscale.lab.zdk.no (~/code/network).
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  # Bluetooth
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
      settings = {
        General = {
          Enable = "Source,Sink,Media,Socket";
          Experimental = true;
        };
      };
    };
  };

  # Set your time zone.
  time.timeZone = "Europe/Oslo";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  # Configure console keymap
  console.keyMap = "no";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.zdk = {
    useDefaultShell = true;
    isNormalUser = true;
    description = "Sondre Knutsen";
    extraGroups = [
      "networkmanager"
      "wheel"
      "libvirtd"
      "scanner"
      "lp"
      "video"
      "input"
      "audio"
      "syncthing"
      "docker"
    ];
    packages = with pkgs; [
      librewolf
    ];
  };

  users.defaultUserShell = pkgs.fish;

  # Enable automatic login for the user.
  services.getty.autologinUser = "zdk";

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  services = {
    xserver = {
      enable = false;
      xkb = {
        layout = "no";
        variant = "nodeadkeys";
      };
    };

    greetd = {
      enable = true;
      settings = {
        default_session = {
          user = "greeter";
          # withUWSM is enabled — must start via uwsm so graphical-session.target
          # (and WantedBy units like quickshell) actually come up.
          command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --cmd '${lib.getExe pkgs.uwsm} start hyprland-uwsm.desktop'";
        };
      };
    };

    smartd = {
      enable = false;
      autodetect = true;
    };

    gvfs.enable = true;
    tumbler.enable = true;

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber = {
        enable = true;
        extraConfig."50-disable-matisse-audio" = {
          "monitor.alsa.rules" = [
            {
              matches = [
                {
                  "device.product.name" = "Starship/Matisse HD Audio Controller";
                }
              ];
              actions = {
                "update-props" = {
                  "device.disabled" = true;
                };
              };
            }
          ];
        };
      };
    };

    udev.enable = true;
    envfs.enable = true;
    dbus.enable = true;

    gnome.gnome-keyring.enable = true;

    libinput.enable = true;

    blueman.enable = true;

    syncthing = {
      enable = true;
    };
  };

  # The user Syncthing (Home Manager) already listens on 37547. Forcing it
  # onto 8384 takes the system service's GUI port, so that unit crash-loops
  # and the switch aborts.
  home-manager.users.zdk.services.syncthing.guiAddress = lib.mkForce "127.0.0.1:37547";

  # FONTS
  fonts.packages = with pkgs; [
    noto-fonts
    fira-code
    noto-fonts-cjk-sans
    jetbrains-mono
    font-awesome
    terminus_font
    victor-mono
    # (nerdfonts.override {fonts = ["JetBrainsMono"];}) # stable banch
    # (nerdfonts.override {fonts = ["FantasqueSansMono"];}) # stable banch

    nerd-fonts.jetbrains-mono # unstable
    nerd-fonts.fira-code # unstable
    nerd-fonts.fantasque-sans-mono #unstable
  ];

  programs = {
    dconf.enable = true;
    fuse.userAllowOther = true;
    gamemode.enable = true;

    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };

    hyprland = {
      enable = true;
      withUWSM = true; # recommended for most users
      xwayland.enable = true; # Xwayland can be disabled.
    };

    hyprlock.enable = true;
    mtr.enable = true;

    nh = {
      enable = true;
    };

    nix-ld = {
      enable = true;
      libraries = [];
    };

    seahorse.enable = true;

    steam = {
      enable = true;
      gamescopeSession.enable = true;
      remotePlay.openFirewall = true;
      dedicatedServer.openFirewall = true;
    };

    thunar.enable = true;
    thunar.plugins = with pkgs; [
      xfce4-exo
      mousepad
      thunar-archive-plugin
      thunar-volman
      tumbler
    ];

    waybar.enable = false;
    winbox = {
      enable = true;
      openFirewall = true;
    };
    xwayland.enable = true;

    fish.enable = true;
    zsh.enable = true;
  };

  # Extra Portal Configuration
  xdg.portal = {
    enable = true;
    wlr.enable = false;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
    configPackages = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal
    ];
  };

  virtualisation.docker.enable = true;

  environment = {
    sessionVariables = {
      STEAM_EXTRA_COMPAT_TOOLS_PATHS = "\${HOME}/.steam/root/compatibilitytools.d";
    };

    systemPackages = with pkgs; [
      # System Packages
      bc
      baobab
      btrfs-progs
      clang
      cmake
      curl
      cpufrequtils
      duf
      findutils
      ffmpeg
      fzf
      glib #for gsettings to work
      glibc
      gsettings-qt
      git
      home-manager
      keepassxc
      killall
      lazygit
      libappindicator
      libnotify
      lutris
      #neovim
      openssl #required by Rainbow borders
      pciutils
      protonup-ng
      stow
      wget
      wine
      # wine-tricks
      xdg-user-dirs
      xdg-utils

      # Hyprland
      btop
      brightnessctl # for brightness control
      cliphist
      jq
      kitty
      networkmanagerapplet
      nvtopPackages.full
      pamixer
      pavucontrol
      playerctl
      polkit_gnome
      hypridle
      kdePackages.qtwayland
      rofi
      swaynotificationcenter
      awww
      unrar
      unzip
      wallust
      wl-clipboard
      wlogout
      xarchiver
      yad

      cursor-cli

      jetbrains.rust-rover
    ];
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  networking.firewall.allowedTCPPorts = [3773];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  nix.settings.experimental-features = ["nix-command" "flakes"];

  # Kingston SFYRD2000G. The WD Black (nvme0) is the system disk and is not part of this.
  fileSystems."/mnt/bulk" = {
    device = "/dev/disk/by-uuid/17e772a0-4531-4f1a-9fda-bd65fed99361";
    fsType = "ext4";
    options = ["noatime"];
  };

  fileSystems."/home/zdk/.local/share/Steam" = {
    device = "/mnt/bulk/Steam";
    fsType = "none";
    options = ["bind"];
    depends = ["/mnt/bulk"];
  };

  fileSystems."/home/zdk/Games" = {
    device = "/mnt/bulk/Games";
    fsType = "none";
    options = ["bind"];
    depends = ["/mnt/bulk"];
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?
}
