# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    extra-sandbox-paths = [ config.programs.ccache.cacheDir ];
  };

  # Bootloader.
  boot = {
    blacklistedKernelModules = [
      # touchpad module which used to break (on suspend / randomly) and spam kernel
      # log with errors.
      "i2c_hid_acpi"
      # without i2c_hid_acpi, the touchpad still works, but it is somehow
      # recognized as a PS/2 mouse. That makes it work for clicking, but other features
      # like scroll / disable while typing don't work, which makes it annoying to type.
      # Also on resume, the module causes keyboard to be stuck for a second when typing
      # the password, you can't make this stuff up
      "psmouse"
    ];
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
  };

  # Hardware acceleration
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Europe/Prague";

  # Select internationalisation properties.
  i18n.defaultLocale = "cs_CZ.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "cs_CZ.UTF-8";
    LC_IDENTIFICATION = "cs_CZ.UTF-8";
    LC_MEASUREMENT = "cs_CZ.UTF-8";
    LC_MONETARY = "cs_CZ.UTF-8";
    LC_NAME = "cs_CZ.UTF-8";
    LC_NUMERIC = "cs_CZ.UTF-8";
    LC_PAPER = "cs_CZ.UTF-8";
    LC_TELEPHONE = "cs_CZ.UTF-8";
    LC_TIME = "cs_CZ.UTF-8";
  };
 # i18n.inputMethod = {
 #   type = "fcitx5";
 #   enable = true;
 #   fcitx5.addons = with pkgs; [
 #     fcitx5-mozc
 #     fcitx5-gtk
 #   ];
 # };

  services = {
    # Enable the KDE Plasma Desktop Environment.
    displayManager.sddm.enable = true;
    desktopManager.plasma6.enable = true;

    # Enable the X11 windowing system.
    # You can disable this if you're only using the Wayland session.
    # ??????
    # So, this is supposed to be for Xorg only
    # but if you disable this, the whole plasma DE disappears 
    # even though it's on wayland???
    xserver = {
      enable = true;
      xkb = {
        layout = "cz";
        variant = "qwerty";
        options = "caps:swapescape";
      };
      autoRepeatDelay = 200;
      autoRepeatInterval = 65;
    };
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };
    # Enable CUPS to print documents.
    printing.enable = true;
    openssh.enable = true;
  };



  # Configure console keymap
  console = {
    # keyMap = "cz-lat2";
    useXkbConfig = true;
  };


  # Enable sound with pipewire.
  hardware.pulseaudio.enable = false;
  security.rtkit.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.karel = {
    isNormalUser = true;
    description = "karel";
    extraGroups = [
      "networkmanager" "wheel" "adbusers" "docker" "uucp" "dialout" "libvirtd"
    ];
    packages = with pkgs; [
      kdePackages.kate
    #  thunderbird
    ];
  };

  programs = {
    firefox.enable = true;
    adb.enable = true;
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        SDL2 glew glfw
        pkgsCross.avr.avrlibc
      ];
    };
    virt-manager.enable = true;
    ccache = {
      enable = true;
      # -- this breaks itself for some reason
      # packageNames = ["platformio"];
    };
  };

  fonts = {
    packages = with pkgs; [
      noto-fonts noto-fonts-cjk-sans
      jetbrains-mono
      iosevka
      # nerdfonts
      # (nerdfonts.override { fonts = ["JetBrainsMono"]; } )
    ];
  };

  # Allow unfree packages
  nixpkgs = {
    config = {
      allowUnfree = true;
      permittedInsecurePackages = with pkgs; [
        "openssl-1.1.1w"
        # "segger-jlink-qt4-796s"
      ];
      # segger-jlink.acceptLicense = true;
    };

    # ccache overlay from nixos wiki, idk what it is
    overlays = [
      (self: super: {
        ccacheWrapper = super.ccacheWrapper.override {
          extraConfig = ''
            export CCACHE_COMPRESS=1
            export CCACHE_DIR="${config.programs.ccache.cacheDir}"
            export CCACHE_UMASK=007
            if [ ! -d "$CCACHE_DIR" ]; then
              echo "====="
              echo "Directory '$CCACHE_DIR' does not exist"
              echo "Please create it with:"
              echo "  sudo mkdir -m0770 '$CCACHE_DIR'"
              echo "====="
              exit 1
            fi
            if [ ! -w "$CCACHE_DIR" ]; then
              echo "====="
              echo "Directory '$CCACHE_DIR' is not accessible for user $(whoami)"
              echo "Please verfy its access permissions"
              echo "====="
              exit 1
            fi
          '';
        };
      })
    ];
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment = {
    sessionVariables = {
      EDITOR = "hx";
      TERMINAL = "alacritty";
      XDG_CACHE_HOME  = "$HOME/.cache";
      XDG_CONFIG_HOME = "$HOME/.config";
      XDG_DATA_HOME   = "$HOME/.local/share";
      XDG_STATE_HOME  = "$HOME/.local/state";

      # Not officially in the specification
      XDG_BIN_HOME    = "$HOME/.local/bin";

      LIBVA_DRIVER_NAME = "iHD";
    };
    systemPackages = with pkgs; [
      ####### compat, testing etc
      xorg.xhost xorg.xkill xorg.xeyes libelf
      # compiling some legacy game
      openssl pkg-config
      # openssl_1_1
      
      ####### nix programs
      nix-index
      
      ####### viewers / editors / tools
      # text
      vim helix
      # typesetting
      (texlive.combine {
        inherit (pkgs.texlive) scheme-medium
        ifoddpage relsize cancel pgfplots;
      })
      tectonic texlab
      # graphical
      inkscape sxiv
      # video
      kdenlive ffmpeg mpv
      # pdf
      zathura
      # terminals
      alacritty screen tmux zellij powerline
      
      ##### tools
      # path navigation
      eza fd fzf tree lf ueberzug mc vimv
      # file operation
      stow git difftastic p7zip unzip file bat
      # pipe operation
      xclip jq
      # process operation
      libnotify killall
      # internet related
      wget curl git gnirehtet wireshark tcpdump
      # monitoring
      sysstat inotify-tools htop btop bcc
      linuxKernel.packages.linux_6_6.cpupower powertop
      intel-gpu-tools libva-utils
      # virtualization
      docker-compose
      # -- managed in programs; how am I supposed to know which to use?
      # virt-manager


      ### programming languages
      # c, c++
      gcc gnumake automake cmake meson ninja clang clang-tools bear
      python312Packages.compiledb
      # c, c++ libraries
      SDL2 SDL2_gfx glfw glew
      # python
      (python3.withPackages(ps: with ps;
        [requests migen python-gitlab]
      ))
      mypy python-launcher # py alias
      # haskell, lean, ocaml
      ghc
      elan # lean4 is too outdated
      opam ocaml dune_3
      # rust
      cargo rustc
      # java
      jre_minimal jdk8
      # others
      zig

      ### hardware dev
      verilator verilog digital arduino arduino-cli digital platformio avrdude
      # nrf-command-line-tools
      
      # -- so, even if you put them to buildDeps and here, it STILL
      # -- won't work unless you use it in a nix-shell. :(
      pkgsCross.avr.buildPackages.gcc 
      pkgsCross.avr.avrlibc
      avrdudess
      # i don't really use these
      simavr
      # -- this is broken -> avr-sim

      # NOTE: esp-idf is installed differently from some flake
      
      # llm junk
      aider-chat chatblade helix-gpt
      
      # games
      wpm

      # fcitx5 fcitx5-mozc fcitx5-gtk kdePackages.fcitx5-configtool
    ];
  };

  hardware.bluetooth = {
    enable = true;

    # -- XXX: this never works
    powerOnBoot = true;
  };

  # -- this runs only after rebuild :(
  # system.activationScripts = {
  #   bluetoothActuallyPowerOnBoot = {
  #     text = "${pkgs.bluez}/bin/bluetoothctl power on";
  #   };
  # };
  #
  # -- todo: make a service

  virtualisation = {
    docker.enable = true;
    # -- XXX: so, I can't make shared dirs work
    libvirtd = {
      enable = true;
      qemu.vhostUserPackages = with pkgs; [virtiofsd];
    };
    spiceUSBRedirection.enable = true;
    # docker-compose.enable = true; -- this doesn't exist
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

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
  system.stateVersion = "24.11"; # Did you read the comment?

}

# home-manager.users.karel = {pkgs, config, lib, ...} : {
#   nixpkgs.config.allowUnfree = true;

#   programs.plasma = {
#     enable = true;
#   };
# };
