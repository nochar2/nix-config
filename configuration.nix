# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  nix.settings.experimental-features = ["nix-command" "flakes"];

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

    # -- This is some applet, doesn't actually enable BT.
    # blueman.enable = true;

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
    extraGroups = [ "networkmanager" "wheel" "adbusers" "docker" "uucp" "dialout"];
    packages = with pkgs; [
      kdePackages.kate
    #  thunderbird
    ];
  };

  # Install firefox.
  programs = {
    firefox.enable = true;
    adb.enable = true;
    nix-ld = {
      enable = true;
    };
  };

  fonts = {
    packages = with pkgs; [
      noto-fonts noto-fonts-cjk-sans jetbrains-mono
      # nerdfonts
      # (nerdfonts.override { fonts = ["JetBrainsMono"]; } )
    ];
  };

  # Allow unfree packages
  nixpkgs.config = {
    allowUnfree = true;
    permittedInsecurePackages = with pkgs; [
      "openssl-1.1.1w"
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
    };
    systemPackages = with pkgs; [
      # compat
      xorg.xhost xorg.xkill xorg.xeyes
      # jdk21
      jdk8
      # etterna
      openssl pkg-config
      # openssl_1_1
      
      ####### viewers / editors / tools
      # text
      vim helix
      # typesetting
      texliveMedium tectonic
      # graphical
      inkscape sxiv
      # video
      kdenlive ffmpeg mpv
      # pdf
      zathura
      # terminal
      alacritty
      
      ##### tools
      # path navigating
      eza fd fzf tree
      # file operations
      stow git difftastic
      # internet related
      wget curl git gnirehtet wireshark tcpdump
      # monitoring
      sysstat inotify-tools htop btop bcc
      linuxKernel.packages.linux_6_6.cpupower
      # misc
      unzip jq powertop xclip killall
      docker-compose
      # virtualization
      virt-manager


      ### programming languages
      # c
      gcc gnumake automake cmake meson ninja
      # python
      (python3.withPackages(ps: with ps;
        [requests migen python-gitlab]
      ))
      python-launcher
      # ocaml
      opam ocaml dune_3
      # rust
      cargo rustc
      # java
      jre_minimal
      # others
      zig lean4

      # hw dev
      verilator verilog digital arduino arduino-cli digital platformio
      # NOTE: esp-idf is installed differently from some flake
      
      # llm junk
      aider-chat
      
      # games
      wpm

      # fcitx5 fcitx5-mozc fcitx5-gtk kdePackages.fcitx5-configtool
    ];
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  virtualisation = {
    docker.enable = true;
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
