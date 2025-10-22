# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config
, pkgs
, pkgs-unstable
, ... }:

# -- I don't understand what this does, just let me use opencv with a functional imshow() please
# -- https://discourse.nixos.org/t/how-to-set-up-opencv4-with-python-bindings-and-a-gui/11998/7
# -- this also takes like 30 minutes to compile
# let python =
#   let packageOverrides = self: super: {
#     opencv4 = super.opencv4.override {
#       enableGtk2 = true;
#       gtk2 = pkgs.gtk2;
#     };
#   };
#   in pkgs.python.override { inherit packageOverrides; self = python;};
# in
{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./ccache-bullshit.nix
      # ./cachix.nix
    ];

  nix.settings = {
    experimental-features = ["nix-command" "flakes" "pipe-operators"];

    # Cachix stuff (needed for prebuilt nvidia drivers)
    # - cachix use nix-community is for non-nixos users
    # - I need this for trusted-public-keys, for some reason, I have no idea,
    #   why is nixos so bad
    # trusted-users = [ "root" "karel" ];
    # substituters = [
      # "https://nix-community.cachix.org"
    # ];
    # trusted-public-keys = [
      # "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    # ];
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
    loader.timeout = 1;
    loader.systemd-boot = {
      enable = true;
      configurationLimit = 5;
    };
    loader.efi.canTouchEfiVariables = true;
    kernelParams = [
      # "mem_sleep_default=s2idle"
    ];
    kernelPackages = pkgs.linuxPackages_6_12;
  };


  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      # Hardware acceleration
      intel-media-driver
      # OpenCL
      # intel-ocl
      # intel-compute-runtime
      intel-compute-runtime-legacy1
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
  # time.timeZone = "Asia/Tokyo";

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
  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;
    fcitx5.addons = with pkgs; [
      fcitx5-mozc
      fcitx5-gtk
    ];
  };

  services = {
    # for experiments
    postgresql = {
      enable = true;
      ensureDatabases = ["testdb"];

      # nope, I can't still use psql as myself :(
      authentication = pkgs.lib.mkOverride 10 ''
        #type database DBuser auth-method
        local all all trust
      '';
      identMap = ''
        # arbitraryMapName systemUser DBUser
        superuser_map karel postgres
      '';
    };

    flatpak.enable = true;

    # not sure if this does anything tbf
    # nixseparatedebuginfod.enable = true;
    

    ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
    };
    displayManager.sddm.enable = true;

    # Enable the KDE Plasma Desktop Environment.
    desktopManager.plasma6.enable = true;
    fwupd.enable = true;

    # -- XXX: I'm not even using syncthing / tailscale anymore
    # tailscale.enable = true;
    # syncthing = {
    #   enable = true;
    #   user = "karel";
    #   group = "users";
    #   dataDir = "/home/karel/sync";
    #   configDir = "/home/karel/.config/syncthing";
    # };
    # 
    cron = {
      # XXX: this is unusable
      enable = true;
      # systemCronJobs = [
      #   "0 7 * * *    karel  /home/karel/scripts/__good/lighttheme"
      #   "1 23 * * *   karel  /home/karel/scripts/__good/darktheme"
      # ];
    };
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
      # desktopManager.gnome.enable = true;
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
  # -- was hardware.pulseaudio in 24.11 and older
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.karel = {
    isNormalUser = true;
    description = "karel";
    extraGroups = [
      "networkmanager" "wheel"
      "adbusers"
      "docker"
      "uucp" # arduino / serial port
      "dialout" # ???
      "video" "input" # tty framebuffer without sudo
      # "libvirtd" <-- this doesn't work?
    ];
    packages = with pkgs; [
      kdePackages.kate
    ];
    # shell = pkgs.nushell;
  };
  users.groups.libvirtd.members = ["karel"];

  programs = {
    direnv.enable = true;
    firefox.enable = true;
    # chromium.enable = true;  # -- WHY TF does this not work???????????????
    adb.enable = true;
    nix-ld = {
      enable = true;
      libraries = with pkgs; [
        # -- haskell Stack is completely fucking broken
        # -- (linker errors, even then it will not work, I've given up)
        # gmp libtinfo conftest
      ];
      # -- this doesn't work for compiling, I've given up and just use shell.nix
      #   SDL2 glew glfw
      #   pkgsCross.avr.avrlibc
      # ];
    };
    virt-manager.enable = true;
    niri.enable = true;
    sway = {
      enable = true;
      wrapperFeatures.gtk = true;  # idk what this does
    };
    # steam.enable = true;

    # you can't have plasma and gnome at the same time without setting this
    # https://github.com/NixOS/nixpkgs/issues/75867
    # ssh.askPassword = pkgs.lib.mkForce "${pkgs.kdePackages.ksshaskpass.out}/bin/ksshaskpass";
  };

  fonts = {
    packages = with pkgs; [
      noto-fonts noto-fonts-cjk-sans
      jetbrains-mono
      nerd-fonts.jetbrains-mono
      iosevka
    ];
  };

  # Allow unfree packages
  nixpkgs = {
    config = {
      allowUnfree = true;
      # allowUnsupportedSystem = true;
      permittedInsecurePackages = [
        "openssl-1.1.1w"
      ];
    };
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

      # -- both of these fail to build
      # ((import <nixos-old> {config = {allowUnsupportedSystem = true;};}).pkgsCross.mingw32.gcc)
      # pkgsCross.mingw32.gcc
      

      ###### Viewers / Editors
      # -- IDEs
      vscode
      # -- terminal text editors
      vim pkgs-unstable.helix
      # -- bookdown generation
      pandoc (pkgs-unstable.rWrapper.override {packages = with pkgs-unstable.rPackages; [bookdown servr]; })
      # -- typesetting
      tectonic
      (texlive.combine {
        inherit (pkgs.texlive) scheme-small
        ifoddpage relsize    # something my uni's template uses
        cancel               # cross out equations
        pgfplots circuitikz  # TikZ
        biblatex             # references
        tabularray           # finally a sane table environment
        csquotes             #
        pdfcrop              # trim pdf to its bounding box on cmdline
        subfigure            # figures within figures, duh

        ### https://tug.ctan.org/info/symbols/comprehensive/symbols-a4.pdf table 309
        mnsymbol             # bunch of dots for playing around
        fdsymbol             # also a bunch of dots
        bbding               # flowers
        ;
      })
      texlab # lsp
      # -- markdown
      retext
      # -- image viewers/editors
      inkscape sxiv krita
      # -- video viewers/editors
      kdePackages.kdenlive ffmpeg mpv
      # -- pdf viewers/editors
      zathura pdftk mupdf poppler_utils
      # -- read web pages offline
      kiwix
      # -- gsettings switching
      glib
      
      ##### tools
      # -- terminal
      alacritty screen tmux zellij
      # -- writing iso media
      isoimagewriter
      # -- documentation
      man-pages
      # -- text tools
      uni
      # -- nix programs
      nix-index nix-tree nix-output-monitor nh nil
      # cachix
      # -- Xorg programs
      xorg.xhost xorg.xkill xorg.xeyes
      # -- ntfs disk fix something ???
      ntfs3g
      # -- shells
      nushell
      # -- path navigation
      eza fd fzf skim tree lf mc vimv
      # -- file operation
      stow p7zip unzip file bat cloc
      # -- git
      git gitg difftastic gh
      # -- misc pipe tools
      xclip jq
      # -- process operation
      libnotify killall
      # -- internet related
      wget curl git gnirehtet wireshark tcpdump nmap sshfs
      # -- monitoring/profiling/performance stuff
      htop btop powertop
      intel-gpu-tools                   # intel_gpu_top
      sysstat  # https://netflixtechblog.com/linux-performance-analysis-in-60-000-milliseconds-accc10403c55
      inotify-tools                     # inotifywait
      bcc python312Packages.kconfiglib  # execsnoop
      linuxPackages.cpupower            # set frequency / power bias
      libva-utils                       # video acceleration
      smartmontools                     # smartctl
      linuxPackages.perf hotspot        # profiling
      # -- virtualization
      docker-compose distrobox
      # -- wine
      wineWowPackages.stableFull winetricks
      # -- scheduled tasks
      cronie kdePackages.kcron

      ##### internet and connectivity
      chromium brave kdePackages.kdeconnect-kde discord aria2
      
      ##### notes, organization, memory
      taskwarrior3 tasksh
      anki-bin ki # mnemosyne

      # (what is this for?)
      # kdePackages.qtwayland
     
      # xdg-mime requires qtpaths
      kdePackages.qtbase

      ##### programming languages
      # -- freepascal gui programs (I use distrobox + fedora instead)
      # lazarus-qt6 fpc qt6Packages.libqtpas
      # sqlite
      sqlite
      # -- c, c++ compilers / linkers
      gcc clang tinycc clang-tools mold-wrapped
      # -- c, c++ build tools
      gnumake automake cmake meson ninja bear
      musl.dev # note: musl-gcc is broken for me, musl-clang with clang works

      # -- c, c++ debug tools
      valgrind gdb
      # -- c, c++ libraries have to be declared in shell.nix files.
      # -- Some packages have <package>.dev version which works without nix-shell
      # -- env but a lot of packages don't (like glfw)
      sdl3.dev
      
      ### python
      (python3.withPackages(pkgs: with pkgs; [
        termplotlib python-magic  # some script for mime type lists
        compiledb # bear alternative
        requests
        migen
        # -- etterna-graph probably
        # pyqt5 lxml numba pyqtgraph
        # -- nuttx
        # -- claude's white noise gen
        sounddevice
        # -- RNK scraping
        playwright
        # -- old arduino esp32 that calls esptool
        pyserial
        # -- graph theory
        networkx matplotlib
        # -- some dubious visualization framework
        dash pandas msgpack
        # -- LSP for Helix
        python-lsp-server
        # -- generate CUDA core from some specification (cheating)
        tinygrad
      ]))
      mypy ty 
      python-launcher # py alias

      # -- rust
      cargo cargo-binstall rustc rust-analyzer sccache
      dioxus-cli rustfmt
      # -- java
      jre_minimal jdk jdt-language-server


      ##### functional languages
      # -- haskell (stack) on Nix is basically completely broken
      # -- (there are like 5 different incompatible ways to install it)
      # (haskellPackages.ghcWithPackages (pkgs: with pkgs; [
      #   cabal-install sdl2 haskell-language-server
      #   clash-ghc
      # ]))
      # ghc
      (haskellPackages.ghcWithPackages (pkgs: with pkgs; [
        pandoc
        pandoc-types
        relude
        haskell-language-server
        cabal-install
        persistent-sqlite
      ]))
      # -- ocaml
      opam ocaml dune_3 ocamlPackages.utop ocamlPackages.ocaml-lsp
      ocamlPackages.utop

      # none of {idris,rocq,ocaml} bother to have functional
      # console prompt by default (readline), you need to run
      # rlwrap <program>
      rlwrap
      
      ##### theorem provers
      # -- coq 8.xx is the last version that has coqide apparently
      # -- coq 9 changes a lot of things (some things are named rocq)
      # -- coqPackages.coqide doesn't exist anymore for some reason
      # -- stdlib looks completely broken (at least when trying in vscode).
      # coq
      # coqPackages.stdlib
      # coqPackages.coq-lsp <---- this is gone
      # -- this needs some other involved nix-shell setup, because
      # -- shit can't just work on its own
      # coqPackages.vscoq-language-server

      # coqPackages.coqide
      # -- idris (`rlwrap idris2` fixes the interactive prompt)
      # idris2 rlwrap
      # idris2Packages.idris2Lsp # this doesn't work (in Helix) whatsoever
      # -- lean4, the lean4 package becomes outdated and breaks about every month
      # elan <- broken, wants to call outdated /nix/.../bin/cc 

      # -- Mathlib seems to want the newestestest -rc version, otherwise
      # -- it will just not compile at all? Also the import paths are broken?
      # pkgs-unstable.lean4
      elan
      # -- not usable in Helix (I tried), but JetBrains IDEA + lean4ij
      # -- looks pretty solid. Vim emulation has better perf than in vscode
      jetbrains.idea-community-bin

      # -- Qt development
      # qtcreator
      # -- qtbase.dev alone doesn't have qmake
      # kdePackages.qtbase
      # kdePackages.qtbase.dev
      # kdePackages.qtbase.debug
      # kdePackages.qtdeclarative
      # kdePackages.qtdeclarative.dev
      # kdePackages.qtquick3d.dev
      # gammaray lldb

      ##### web development
      # `nodejs-slim` doesn't have npm
      # for now, let's make sure this works before exploring pnpm and bun
      nodejs

      # -- there is nodePackages.browser-sync but I have never figured it out.
      # -- I would just use vite, which is not in nixpkgs, you have to use npm/bun/whatever

      ##### other weird languages
      zig rescript-language-server


      ##### hardware dev
      # -- logic gates
      digital
      # -- HDL
      verilator verilog gtkwave
      # ghdl ghdl-gcc vhdl-ls nvc # <-- fails on unstable
      # -- programming MCUs
      arduino arduino-ide arduino-cli platformio avrdude arduino-language-server
      # -- electronics design
      kicad-small
      # -- arduino's toolchain
      gcc-arm-embedded
      
      # -- so, even if you put them to buildDeps and here, it STILL
      # -- won't work unless you use it in a nix-shell. :(
      pkgsCross.avr.buildPackages.gcc 
      pkgsCross.avr.avrlibc

      # -- WARNING: gigantic pile of vomit
      # quartus-prime-lite

      # I use ESP-IDF from some flake command, see the wiki page idk
      
      ##### LLM frontends
      # aider-chat -- outdated
      chatblade helix-gpt
      # cherry-studio
      # lmstudio
      
      ### games
      # wpm    <- fake productivity :(
      # taisei <- the fireworks now make me sick
      #           also don't feel like memorizing half the patterns
      # 
      # steam <- this provides the `steam` binary, but I can't run it,
      #          I'm getting some vulkan errors
      stellarium

      ### japanese input
      # fcitx5 fcitx5-mozc fcitx5-gtk kdePackages.fcitx5-configtool

      ### niri / weird stuff window manager people typically use
      rofi-wayland
      # fuzzel wlsunset gammastep waybar
    ];

    shellAliases = {
      "musl-gcc" = "${pkgs.musl}/bin/musl-gcc";
    };
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  virtualisation = {
    docker.enable = true;
    # docker-compose.enable = true; -- this doesn't exist
    
    # -- qemu / libvirt
    # -- XXX: so, I can't make shared dirs work
    libvirtd = {
      enable = true;
      qemu.vhostUserPackages = with pkgs; [virtiofsd];
    };
    spiceUSBRedirection.enable = true;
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
  networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?

}

# I use stow instead of home-manager.
