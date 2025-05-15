# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

# let unstable = import channel:nixpkgs-unstable {}; in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./ccache-bullshit.nix
    ];

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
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
      # the password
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

  # -- japanese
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
    fwupd.enable = true;
    flatpak.enable = true;
    # ollama.enable = true;

    # default config says:
    # > Enable the X11 windowing system.
    # > You can disable this if you're only using the Wayland session.
    # ??????
    # So, this is supposed to be for Xorg only
    # but if you disable this, the whole plasma DE disappears 
    # even though it's on wayland???
    xserver = {
      enable = true;
      # you might still need to reapply this in plasma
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
  # -- this is from v25.05
  # services.pulseaudio.enable = false;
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
        # haskell Stack is completely fucking broken
        # gmp libtinfo conftest
      ];
      #   SDL2 glew glfw
      #   pkgsCross.avr.avrlibc
      # ];
    };
    # virt-manager.enable = true;
    ccache = {
      enable = true;
      # -- this breaks itself for some reason
      # packageNames = ["platformio"];
      #
      packageNames = [
        # ============== FUCK OFF WITH THIS SHIT =====================
        # This causes basically the entire OS to recompile from source
        # I don't want to wait 80 hours with loud fans just to have a chance
        # of some other projects being cached by ccache
        # ============================================================
        # 
        # -- this causes the entire kde to recompile i guess
        # "libadwaita"
        # "qemu-for-vm-tests"  "sdl3" "sdl2-compat" "ffmpeg"
      ];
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
      allowUnsupportedSystem = true;
      permittedInsecurePackages = [
        "openssl-1.1.1w"
        # "segger-jlink-qt4-796s"
      ];
      # === this causes the entire OS to recompile too ===
      # replaceStdenv = { pkgs }: pkgs.ccacheStdenv;
      # ==================================================
      # segger-jlink.acceptLicense = true;
    };

    # ccache overlay from nixos wiki, idk what it is
    overlays = [
      (self: super: {
        ccacheWrapper = super.ccacheWrapper.override {
          extraConfig = ''
            export CCACHE_COMPRESS=1
            export CCACHE_SLOPPINESS=random_seed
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
      # wine
      wineWowPackages.stable winetricks

      # -- both of these fail to build
      # ((import <nixos-old> {config = {allowUnsupportedSystem = true;};}).pkgsCross.mingw32.gcc)
      # pkgsCross.mingw32.gcc
      
      ####### nix programs
      nix-index nix-tree nix-output-monitor
      
      ###### documentation
      man-pages
      
      ####### viewers / editors / tools
      # text
      vim helix
      # bookdown generation
      pandoc (rWrapper.override {packages = with rPackages; [bookdown servr]; })
      # typesetting
      tectonic
      (texlive.combine {
        inherit (pkgs.texlive) scheme-small
        ifoddpage relsize cancel pgfplots circuitikz biblatex tabularray
        csquotes;
      })
      texlab # lsp
      # graphical
      inkscape sxiv krita
      # video
      kdePackages.kdenlive ffmpeg mpv
      # pdf
      zathura pdftk mupdf poppler_utils
      # terminals
      alacritty screen tmux zellij powerline
      # installing iso media
      isoimagewriter
      # net tools
      nmap
      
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

      ##### organization
      planify # todoist

      ##### programming languages
      # c, c++
      gcc gnumake automake cmake meson ninja clang clang-tools bear musl.dev
      # python312Packages.compiledb # -- this is gone in nixos-unstable
      ### c, c++ libraries:
      ### declared in shell.nix files. You can try <package>.dev so it builds
      ### without the nix-shell env but sometimes that doesn't exist
      ### (e.g. sdl3-ttf)
      
      # python
      (python3.withPackages(pkgs: with pkgs;
        [requests migen python-gitlab compiledb]
      ))
      mypy python-launcher # py alias
      ### funcprog: haskell, lean, ocaml
      # (haskellPackages.ghcWithPackages (pkgs: with pkgs; [
      #   cabal-install sdl2 haskell-language-server
        # clash-ghc
      # ])) 
      elan # lean4 is too outdated
      opam ocaml dune_3
      idris2
      # idris2Packages.idris2Lsp # this doesn't work (in Helix) whatsoever
      # rust
      cargo rustc
      # java
      jre_minimal jdk8
      # zig
      zig
      # nix lsp
      nil
      # web development
      bun

      ##### hardware dev
      # logic gates
      digital
      # HDL
      verilator verilog gtkwave
      # ghdl ghdl-gcc vhdl-ls nvc # <-- fails on unstable
      # microchips
      arduino arduino-ide arduino-cli platformio avrdude
      # electronics design
      kicad-small
      # nrf-command-line-tools
      
      # -- so, even if you put them to buildDeps and here, it STILL
      # -- won't work unless you use it in a nix-shell. :(
      pkgsCross.avr.buildPackages.gcc 
      pkgsCross.avr.avrlibc
      # i don't really use these
      simavr
      # -- this is broken -> avr-sim

      # NOTE: esp-idf is installed differently from some flake
      
      ##### llm junk
      # aider-chat -- outdated
      chatblade helix-gpt
      cherry-studio
      # pkgs-unstable.ollama

      
      # games
      wpm

      # fcitx5 fcitx5-mozc fcitx5-gtk kdePackages.fcitx5-configtool
    ];

    shellAliases = {
      "musl-gcc" = "${pkgs.musl}/bin/musl-gcc";
    };
  };

  hardware.bluetooth = {
    enable = true;

    # -- XXX: this doesn't work on 2411, but works on unstable (2505)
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

    # -- qemu / libvirt
    # libvirtd = {
    #   enable = true;
    #   qemu.vhostUserPackages = with pkgs; [virtiofsd];
    # };
    # spiceUSBRedirection.enable = true;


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
