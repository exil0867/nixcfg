{
  config,
  lib,
  vars,
  unstable,
  stable,
  system-definition,
  inputs,
  ...
}: let
  plasmaConfig = import ../../modules/desktops/plasma-prefs.nix;
in {
  imports =
    [
      ./hardware-configuration.nix
      inputs.nixvim-unstable.nixosModules.nixvim
      # ../../modules/programs/neovim
      ../../modules/programs/flatpak.nix
      ../../modules/programs/games.nix
      ../../modules/services/rclone-sftp.nix
      ../../modules/services/mounter.nix
      ../../modules/services/immich-sync.nix
      ../../modules/services/sync-secrets.nix
      ../../modules/services/metrics-agent
      ../../modules/programs/backup-android
      ../../modules/programs/cloudflare-tunnel.nix
      ../../modules/programs/jellyfin-player.nix
      ../../modules/programs/obs.nix
      ../../modules/hardware/mouse.nix
      ../../modules/desktops/niri
    ]
    ++ (import ../../modules/hardware/kairos)
    ++ (import ../../modules/desktops/virtualisation);

  # Boot Options
  boot = {
    kernelPackages = unstable.linuxPackages_testing;
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 3;
      };
      efi = {
        canTouchEfiVariables = true;
      };
      timeout = 5;
    };
  };

  nix.settings = {
    substituters = [
      # "https://cache.garnix.io"
      "https://freesmlauncher.cachix.org"
    ];
    trusted-public-keys = [
      # "cache.garnix.io:CTFPyKSLcx5RMJKfLo5EEPUObbA78b0YQ2DTCJXqr9g="
      "freesmlauncher.cachix.org-1:Jcp5Q9wiLL+EDv8Mh7c6L9xGk+lXr7/otpKxMOuBuDs="
    ];
  };

  users.users.${vars.user} = {
    # openssh.authorizedKeys.keys = [];
  };

  age.secrets."metrics/token".file = ../../secrets/metrics/token.age;

  services.metrics-agent = {
    enable = true;
    serverUrl = "https://exil.kyrena.dev";
    authTokenFile = config.age.secrets."metrics/token".path;
    interval = 5;
    gpu = "nvidia";
  };

  mounter.mounts = [
    {
      mountPoint = "/mnt/PNY-CS900-120GB";
      deviceUUID = "f1afb020-5567-41a3-943b-c20320886c21";
      user = "exil0681";
      group = "users";
    }
    {
      mountPoint = "/mnt/TOSHIBA-MQ04ABF100-1TB";
      deviceUUID = "05c63c90-8c1b-4aba-b17c-88ba2f117e1c";
      user = "exil0681";
      group = "users";
    }
  ];

  syncSecrets = {
    enable = true;
    secretsDir = "/home/${vars.user}/Develop/nixcfg/secrets";
    user = vars.user;
    group = "users";
    firewallAllowedCidrs = [
      "10.0.0.0/8"
      "172.16.0.0/12"
      "192.168.0.0/16"
      "100.64.0.0/10"
    ];
    firewallAllowedCidrs6 = [
      "fc00::/7"
      "fe80::/10"
    ];
  };

  programs.backup-android.enable = true;
  programs.cloudflare-tunnel.enable = true;

  networking = {
    hostName = "kairos";
    networkmanager.enable = true;
  };

  services.libinput.mouse.accelProfile = "flat";

  services.pulseaudio.enable = false;
  age.secrets."immich/sync" = {
    file = ../../secrets/immich/sync.age;
    owner = "exil0681"; # Service user must own the secret file
    mode = "0400";
  };

  services.ollama = {
    enable = false;
    package = unstable.ollama-cuda;
    user = "ollama";
    group = "ollama";
  };

  # systemd.services.ollama.serviceConfig = {
  #   DynamicUser = lib.mkForce false;
  #   PrivateUsers = lib.mkForce false;
  # };

  services.open-webui = {
    enable = false;
    port = 8088;
  };

  services.immich-sync = {
    enable = true;
    user = "exil0681";
    environmentFile = config.age.secrets."immich/sync".path;
    paths = ["/home/exil0681/Downloads/"];
    deleteUploaded = true;
    deleteDuplicates = true;
    concurrency = 5;
  };

  plasma = {
    enable = false;
    defaultSession = "plasma";
    lookAndFeel = "org.kde.breezedark.desktop";
    plasmaManager = inputs.plasma-manager-unstable.homeModules.plasma-manager;
    panels = [
      {
        location = "top";
        height = 48;
        screen = 0;
        floating = false;
        widgets = [
          {name = "org.kde.plasma.kickoff";}
          {
            name = "org.kde.plasma.icontasks";
            config.General = {
              showOnlyCurrentScreen = true;
            };
          }
          {name = "org.kde.plasma.marginsseparator";}
        ];
      }
      {
        location = "top";
        height = 48;
        screen = 1;
        floating = false;
        widgets = [
          {name = "org.kde.plasma.kickoff";}
          {
            name = "org.kde.plasma.icontasks";
            config.General = {
              launchers = [
                "applications:org.kde.dolphin.desktop"
                "applications:librewolf.desktop"
              ];
              showOnlyCurrentScreen = true;
            };
          }
          {name = "org.kde.plasma.marginsseparator";}
          {
            systemTray.items = {
              shown = [
                "org.kde.plasma.clipboard"
                "org.kde.plasma.volume"
                "org.kde.plasma.bluetooth"
              ];
              hidden = ["org.kde.plasma.networkmanagement"];
            };
          }
          {digitalClock = {};}
        ];
      }
    ];
    shortcuts = plasmaConfig.shortcuts;
    configFile = plasmaConfig.configFile;
    dataFile = plasmaConfig.dataFile;
  };

  programs.ssh.askPassword = lib.mkForce "${unstable.seahorse}/libexec/seahorse/ssh-askpass";
  services.displayManager.sddm.enable = lib.mkForce false;

  gnome = {
    enable = true;

    displayManager.defaultSession = "gnome";
    monitorsXml = ./monitors.xml;

    nightLight = {
      enable = true;
      temperature = 4000;
    };

    favorites = [
      "librewolf.desktop"
      "org.gnome.Nautilus.desktop"
      "org.gnome.Console.desktop"
    ];

    webShortcuts = {
      github = {
        name = "GitHub";
        url = "https://github.com";
        icon = "github";
      };

      nixpkgs = {
        name = "Nix Packages";
        url = "https://search.nixos.org/packages";
        icon = "nix-snowflake";
      };

      nixos-options = {
        name = "NixOS Options";
        url = "https://search.nixos.org/options";
        icon = "nix-snowflake";
      };
    };

    interface = {
      colorScheme = "prefer-dark";
      clockShowDate = true;
      clockShowSeconds = false;
    };

    fileManager = {
      confirmTrash = false;
      defaultView = "list-view";
      useTreeView = true;
      sortDirectoriesFirst = true;
      showCreateLink = true;
    };

    wm = {
      focusMode = "click";
      buttonLayout = "appmenu:minimize,maximize,close";
    };

    extraDconfSettings = {
      "org/gnome/desktop/peripherals/mouse" = {
        accel-profile = "flat";
        speed = 0.0;
      };

      "org/gnome/mutter" = {
        workspaces-only-on-primary = false;
      };
    };
  };

  jellyfin-player = {
    enable = true;
  };

  git = {
    enable = true;
  };

  hardware = {};

  flatpak = {
    enable = true;
    extraPackages = [
      "com.usebottles.bottles"
    ];
  };

  programs.nix-ld.enable = true;

  fonts.packages = with system-definition; [
    roboto
    inter
  ];

  environment = {
    systemPackages =
      (with system-definition; [
        ungoogled-chromium
        git
        # jetbrains.rider
        # jetbrains.webstorm
        # jetbrains.pycharm
        # vscode
        keepassxc
        libreoffice
        # librewolf
        sshpass
        gimp
        # discord
        # bruno
        obs-studio
        source-sans-pro
        inkscape
        # dbeaver-bin
        # obsidian
        handbrake
        krita
        transmission_4-qt
        bubblewrap
        zed-editor
        android-tools
        # gajim
        joplin-desktop
        # aspell
        # aspellDicts.en
        wl-clipboard
        # antigravity-fhs
        # opencode
        kdePackages.breeze-icons
        nixos-icons
        blender
      ])
      ++ (with system-definition.kdePackages; [
        kate
        # partitionmanager
        kdenlive
        # kcalc
        # sonnet
        # plasma-systemmonitor
      ])
      ++ (with stable; [
        # Apps
      ])
      ++ [
        # inputs.freesmlauncher.packages.${system-definition.system}.default
      ];
  };

  # age.secrets."tailscale/preauth-kairos".file = ../../secrets-sync/tailscale/preauth-kairos.age;
  # tailscale = {
  #   enable = false;
  #   authKeyFile = config.age.secrets."tailscale/preauth-kairos".path;
  #   loginServer = "http://192.168.1.5:8181";
  # };

  distroboxDev = {
    enable = true;
    defaultTemplate = "arch-base";
  };

  # Faster swap for desktop responsiveness under memory spikes.
  zramSwap = {
    enable = true;
    memoryPercent = 25;
    algorithm = "zstd";
  };

  home-manager.users.${vars.user} = {
    imports = [
      inputs.plasma-manager-unstable.homeModules.plasma-manager
      ../../modules/utilities/media-mime.nix
      # ../../modules/services/flameshot.nix
      ../../modules/services/code-boxes
      ../../modules/services/gradia.nix
    ];
    mediaMime = "mpv.desktop";
    programs = {
      plasma = {
        powerdevil = {
          AC = {
            autoSuspend = {
              action = "nothing";
              idleTimeout = null;
            };
            dimDisplay = {
              enable = true;
              idleTimeout = 600;
            };
            turnOffDisplay = {
              idleTimeout = 1200;
              idleTimeoutWhenLocked = 1200;
            };
            powerButtonAction = "showLogoutScreen";
            powerProfile = "performance";
          };
        };
        input = {
          mice = [
            {
              accelerationProfile = "none";
              enable = true;
              leftHanded = false;
              middleButtonEmulation = false;
              name = "USB Gaming Mouse";
              naturalScroll = false;
              productId = "fc30";
              scrollSpeed = 1;
              vendorId = "04d9";
            }
          ];
        };
      };
      librewolf = {
        enable = true;
        package = system-definition.librewolf-bin;
        settings = {
          "webgl.disabled" = false;
          "privacy.clearOnShutdown.history" = false;
          "privacy.clearOnShutdown.cookies" = false;
          "privacy.resistfingerprinting" = false;
        };
      };
      # vscode = {
      #   enable = true;
      #   profiles.default.extensions = [
      #     system-definition.vscode-extensions.ms-vscode-remote.remote-ssh
      #     system-definition.vscode-extensions.ms-vscode-remote.remote-containers
      #     system-definition.vscode-extensions.ms-vscode-remote.remote-ssh-edit
      #     system-definition.vscode-extensions.jnoortheen.nix-ide
      #   ];
      #   profiles.default.userSettings = {
      #     "editor.wordWrap" = "on";
      #     "github.copilot.enable" = {
      #       "*" = false;
      #     };
      #     "github.copilot.advanced" = {
      #       "enabled" = false;
      #     };
      #     "github.copilot.nextEditSuggestions" = {
      #       "enabled" = false;
      #     };
      #   };
      # };
    };
  };
}
