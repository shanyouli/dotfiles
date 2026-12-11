{ modulesPath, ... }: {
  imports = [
    "${modulesPath}/virtualisation/lxc-container.nix"
    ./lxd.nix
    ./orbstack.nix
  ];
  boot.loader.systemd-boot.enable = false;
  # The global useDHCP flag is deprecated, therefore explicitly set to false here.
  # Per-interface useDHCP will be mandatory in the future, so this generated config
  # replicates the default behaviour.
  networking.useDHCP = false;
  networking.interfaces.eth0.useDHCP = true;
  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";
  console = {
    font = "Lat2-Terminus16";
    keyMap = "us";
  };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Configure keymap in X11
  # services.xserver.layout = "us";
  # services.xserver.xkbOptions = "eurosign:e";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable sound.
  # sound.enable = true;
  # hardware.pulseaudio.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  # users.users.alice = {
  #   isNormalUser = true;
  #   extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
  # };

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  # system.stateVersion = "21.05"; # Did you read the comment?

  # As this is intended as a stadalone image, undo some of the minimal profile stuff
  # documentation.enable = true;
  documentation.nixos.enable = true;
  # environment.noXlibs = false;

  # modules config
  # 无头容器（OrbStack/LXD）：GUI 类模块（fonts/browser/terminal/media GUI/tg/rime 等）
  # 无显示服务不可用，故只启用 CLI/TUI 与服务域。
  modules = {
    network.qbittorrent = {
      enable = true;
      enGui = false;
    };
    editor = {
      default = "nvim";
      helix.enable = true;
      emacs.enable = true;
    };
    dev = {
      bash.enable = true;
      cc.enable = true;
      java = {
        enable = true;
        versions = [
          "oracle-21.0.1"
          "liberica-8u392+9"
        ];
        global = "oracle-21.0.1";
      };
      lua.enable = true;
      nix.enable = true;
      rust.enable = true;
      python = {
        enable = true;
        versions = [
          "3.12"
          "3.10"
          "3.11"
        ];
        global = "3.11";
      };
      js.enable = true;
      go.enable = true;
      scheme.enable = true;
      zig.enable = true;
      jujutsu.enable = true;
      nh.enable = true;
      lix.enable = true;
      ai.enable = true;
      fmt = {
        toml.enable = true;
        python.enable = true;
        bash.enable = true;
        lua.enable = true;
        fennel.enable = true;
        nix.enable = true;
        markdown.enable = true;
        js-beautify.enable = true;
      };
    };

    shell = {
      default = "zsh";
      bash.enable = true;
      fish.enable = true;
      nushell.enable = true;
      carapace.enable = true;
      direnv.enable = true;

      prompt.default = "oh-my-posh";
      nix-your-shell.enable = true;
      zsh.zinit.enable = true;

      vivid.enable = true;
      zoxide.enable = true;
      atuin.enable = true;
      nix-index.enable = true;
    };

    files = {
      archive.default = "ouch";
      rsync.enable = true;
      trash.enable = true;
      yazi.enable = true;
    };

    tools = {
      navi.enable = true;
      adb.enable = true;
      ugrep.enable = true;
      db.enable = true;
      modern.enable = true;
      fastfetch.enable = true;
      herdr.enable = true;
      translate = {
        enable = true;
        deeplx = {
          enable = false;
          service.startup = false;
        };
      };
    };

    media = {
      enable = true;
      stream.enable = true;
      music = {
        default = "mpd";
        cmus.enable = true;
        kew.enable = true;
        musikcube.enable = true;
        ncmpcpp.enable = true;
      };
    };
    services = {
      db.mysql = {
        enable = true;
        service.startup = false;
      };
      download.aria2 = {
        enable = true;
        service.startup = false;
      };
      media.mpd = {
        default = "ncmpcpp";
        service.startup = false;
      };
      nginx = {
        enable = true;
        workDir = "/opt/nginx";
        www.enable = true;
        service.startup = false;
      };
      proxy = {
        default = "sing-box";
        clash.enable = true;
        service.enable = true;
        service.startup = false;
      };
      files.alist = {
        enable = false;
        service.startup = false;
      };
    };

    shell.multiplexer = {
      default = "tmux";
      tmux.service.startup = false;
      rex.enable = true;
    };

    security.gpg = {
      enable = true;
      cacheTTL = 360000;
    };
    security.gopass = {
      enable = true;
      enGui = false;
    };
    dev.git = {
      enable = true;
      enGui = false; # 使用网页管理 github
    };
    dev.just.enable = true;
  };
}
