# STILL_MANUAL: adding Home Manager repo

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ inputs, pkgs, ... }:

{
  imports = [ # Include the results of the hardware scan.
    ./hardware-configuration.nix
    <home-manager/nixos>
  ];

  # --------------
  #  BOOTLOADER
  # --------------

  boot = {
    blacklistedKernelModules = [
      # touchpad module which completely breaks upon resume from suspend
      # and spams dmesg with error messages. Very random errors that sometimes persist
      # on reboot, module reload doesn't work
      "i2c_hid_acpi"
      # if i2c_hid_acpi is dead, the touchpad still works, but it is somehow
      # recognized as a PS/2 mouse. That makes it work for clicking, but other features
      # like scroll / disable while typing don't work, which makes it annoying to type.
      # I'd rather have no touchpad then.
      "psmouse"
    ];
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 10;
      };
      efi.canTouchEfiVariables = true;
    };
    plymouth = {
      enable = true;
    };
    extraModprobeConfig = ''
      options usbcore autosuspend=0
    '';
    kernelPackages = pkgs.linuxPackages_latest;
  };

  systemd = {
    extraConfig = ''
      DefaultTimeoutStopSpec=7s
    '';
  };




  # ------------
  #  NETWORK
  # ------------
  networking = {
    hostName = "din";
    # Enable networking
    networkmanager.enable = true;

    # yo, why is this enabled by default without telling anything?
    # that's not cool
    firewall.enable = false;
  };

  # -------------
  # FONTS
  # -------------
  fonts = {
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk
      jetbrains-mono
      nerdfonts
      ( nerdfonts.override { fonts = ["JetBrainsMono"]; } )
    ];

  };
    
  

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";


  # -------------
  #  TIME
  # -------------
  time.timeZone = "Europe/Prague";


  # ----------------------
  #  LOCALE
  # ----------------------
  i18n = {
    defaultLocale = "cs_CZ.UTF-8";
    extraLocaleSettings = {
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
  };


  
  # ------------------------------
  #  SERVICES
  # ------------------------------

  virtualisation = {
    docker = {
      enable = true;
    };
  };

  services = {

    syncthing = {
      enable = true;
    };

    openssh = { 
      enable = true; 
    };

      # TODO no time to manage this at all
    # nfs.server = {
      # enable = false;

      # it should be like bind mounted to some common directory if you want to share
      # multiple directories? the wiki says use some export dir but I don't see why
      # exports = ''
        # /home/karel 192.168.1.0/24(rw,sync,no_subtree_check)
      # '';
    # };

    displayManager = {
      # Enable automatic login for the user.
      autoLogin = {
        enable = true;
        user = "karel";
      };
    };

    # ??????
    # So, this is supposed to be for Xorg only
    # but if you disable this, the whole plasma DE disappears 
    # even though it's on wayland???
    xserver = {
      enable = true; 
      # desktopManager.gnome.enable = true;
      # displayManager.gdm.enable = true; 
      xkb = {
        layout = "cz";
        variant = "qwerty";
        options = "caps:swapescape";
      };
      autoRepeatDelay = 220;
      autoRepeatInterval = 65;
    };

    # Enable the KDE Plasma Desktop Environment.
    desktopManager.plasma6.enable = true;

    # Enable touchpad support (enabled default in most desktopManager).
    # services.xserver.libinput.enable = true;

    # Enable CUPS to print documents.
    printing = {
      enable = true;
    };

    # libinput = {
      # enable = true;
      # mouse = {
        # accelSpeed = "-0.5";
      # };
    # };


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
  };

  # Configure console keymap
  console = {
    useXkbConfig = true;
    # keyMap = "cz-lat2";
  };



  # -------------------
  # BLUETOOTH / AUDIO
  # -------------------
  
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    pulseaudio.enable = false;
  };

  # -------------------
  #  NIX
  # -------------------
  # nix.extraOptions = ''
  #   enable-experimental-features nix-command
  # '';
  nix.package = pkgs.lix;
  nix.settings.experimental-features = [
    "nix-command" "flakes"
  ];


  # -------------------
  #  NIXPKGS
  # -------------------
  nixpkgs.config = {
    # Allow unfree packages
    allowUnfree = true;
  };

  # ????
  # nixpkgs.texlive.combined.scheme-basic = {
    # enable = true;
  # };

  # -------------------
  #  SECURITY
  # -------------------
  security.rtkit.enable = true;



  # ----------------
  #  SYSTEM VERSION
  # ----------------
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.05"; # Did you read the comment?


  # -------------------
  #  PROGRAMS
  # -------------------
  programs = {
    # (Nothing. I use home-manager instead.)

    # Some programs need SUID wrappers, can be configured further or are
    # started in user sessions.
    # programs.mtr.enable = true;
    # programs.gnupg.agent = {
    #   enable = true;
    #   enableSSHSupport = true;
    # };

    nix-ld = {
      enable = true;
    };

    neovim = {
      enable = true;
      package = inputs.neovim-nightly-overlay.packages.${pkgs.system}.default;
    };
  };


  # -------------
  #  USERS 
  # -------------
  users.users.karel = {
    isNormalUser = true;
    description = "karel";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    packages = with pkgs; [
      kdePackages.kate
    #  thunderbird
    ];
  };

  # ----------------
  #  ENVIRONMENT
  # ----------------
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

    # idu what the difference really is
    variables = {
      PATH = "$HOME/.local/bin:$HOME/scripts";
    };

    systemPackages = with pkgs; [
      ########## text editors
    	vim helix

      ########## utils / system tools
    	curl wget htop aria2 file jq powertop 
      nvtopPackages.full fzf ripgrep tree shellcheck
      lynx git subversion rsync pass ueberzug
      bcc libnotify kjv xcolor linux-wifi-hotspot haveged
      iperf3 acpica-tools gdb unzip brightnessctl inotify-tools
      dex mupdf pdftk

      # lua for nvim
      lua51Packages.lua
      lua51Packages.luarocks

      # obscure packages for school
      darcs

      # xdg-query complains if you don't have this
      kdePackages.qtbase

      # ????????
      dell-command-configure
      # xwayland        probably unneeded

      ############## container stuff
      # broken or idk wtf
      podman podman-desktop 
      # you only need one of these two
      docker-client # docker
      docker-compose
      qemu # forgot what I used this for



      ########## nix stuff
      nix-index nix-du

      ########## gui stuff
      sxiv nsxiv obsidian anki krita xorg.xeyes sqlitebrowser


      ######### programming
      # c programming
      gcc gnumake automake cmake meson ninja 
      # c libraries
      gmp mpir
      # python
      (python3.withPackages(ps: with ps; 
        [requests]
      ))
      python-launcher # just `py`, not sure if it provides more
      # others
      zig rustup ruby jre_minimal android-tools 
      
      ##############
      # video edit
      kdenlive ffmpeg

      ################
      # math
      sageWithDoc
      # theorem provers (completely broken sadly)
      elan # version manager, `lean4` is included, `mathlibtools` is for lean3 and obsolete
      idris2  # `idris` is an old version
      coq coqPackages.coqide 
      agda

      activitywatch  # `aw-qt`, `aw-server` and friends, doesnt actually work last time I checked


      ########### texlive
      # nixpkgs.texlive.combined.scheme-medium
      # nixos.wiki/wiki/TexLive says completely different names wtf
      # texliveFull
      texliveMedium tectonic      

      ########## perf and friends
      linuxKernel.packages.linux_6_6.perf
      linuxKernel.packages.linux_6_6.cpupower
      hotspot

      ########## hardware development
      quartus-prime-lite   # obscenely large
      verilator
      vhdl-ls
      verilog
      digital

      ########## games
      wpm
    ];
  };


  # ----------------------------------------------------- #
  #               HOME MANAGER                            
  # ------------------------------------------------------#

  # NOTE: idk what the pkgs config lib means

  home-manager.backupFileExtension = "nixbak";
  home-manager.users.karel = { pkgs, config, lib, ... } : {
    nixpkgs.config.allowUnfree = true;
    
    home.packages = [  pkgs.firefox  ];

    # install Nix user repo
    nixpkgs.config.packageOverrides = pkgs: {
      # eh, this doesn't cache the download (tries to refetch it everytime)
      # last time I tried the fixed version in readme it didnt work
      # and im too lazy to figure out the current url and hash
      nur = import (builtins.fetchTarball {
        url = "https://github.com/nix-community/NUR/archive/master.tar.gz";
      }) {
        inherit pkgs;
      };
    };

    xdg = {
      userDirs = {
        enable = true;
        createDirectories = false;
        documents = "${config.home.homeDirectory}/dox";
        download = "${config.home.homeDirectory}/dl";
        music = "${config.home.homeDirectory}/mus";
        pictures = "${config.home.homeDirectory}/pix";
        videos = "${config.home.homeDirectory}/vid";
      };

      mimeApps = {
        enable = true;
        defaultApplications = {
          "application/pdf" = "zathura.desktop";
          "image/*" = [
            "sxiv.desktop"
            "gwenview.desktop"
            "krita.desktop"
          ];
        };
      };
    };

    services = {
      activitywatch = {
        enable = true;
        # package = pkgs.aw-qt;
      };

      easyeffects = {
        enable = true;
      };
    };

    programs = {
      mpv = {
        enable = true;
        config = {
          hr-seek = true;
        };
      };

      alacritty = {
        enable = true;
        settings = {
          colors.primary = {
            foreground = "#000000";
            background = "#ffffe0";
          };
        };
      };

      bash = {
        enable = true;
        enableVteIntegration = true;

        historyControl = ["ignoredups"];
        
        shellAliases = 
        let 
          # custom script, something like xdg-open
          opener = "open-file-somehow"; 
        in {
          ".."     = "cd ..";
          "..."    = "cd ...";
          "...."   = "cd ....";
          "....."  = "cd .....";
          "......" = "cd ......";
          "d" = "dmesg";
          "e" = "$EDITOR";
          "f"     = "     fd . .     --type file      | fzf -e | xargs ${opener}";
          "ff"    = "     fd . $HOME --type file      | fzf -e | xargs ${opener}";
          "fff"   = "     fd . /     --type file      | fzf -e | xargs ${opener}";

          # you can't have alias fd="..." and the actual fd binary
          # at the same time according to nix :(   so g[g[g]]d it is
          "gd"    = "cd $(command fd . .     --type directory | fzf -e)";
          "ggd"   = "cd $(command fd . $HOME --type directory | fzf -e)";
          "gggd"  = "cd $(command fd . /     --type directory | fzf -e)";
          "gw"    = "cd $(dirname $(command fd . .     --type file | fzf -e))";
          "ggw"   = "cd $(dirname $(command fd . $HOME --type file | fzf -e))";
          "gggw"  = "cd $(dirname $(command fd . /     --type file | fzf -e))";
          "g" = "git";
          "h" = "htop";
          "l" = "ls";
          "ll" = "ls -l";
          "m"  = "make";
          "mk" = "make -j$(nproc)";
          "o"  = "${opener}";
          "rm" = "rm -I";
          "sl" = "ls";  
        };
        shellOptions = [
          "histappend"
          "autocd"
          "cdspell"
        ];
      };

      bat = {
        enable = true;
      };

      btop = {
        enable = true;
        settings = {
          color_theme = "paper";
        };
      };

      bun = {
        enable = true;
      };

      eza = {
        enable = true;
        extraOptions = [
          "--group-directories-first"
          "--icons=always"
        ];
      };

      fd = {
        enable = true;
        extraOptions = [
          "--no-ignore"
        ];
      };

      git = {
        enable = true;
        aliases = {
          a = "add";
          d = "diff";
          l = "log";
          co = "checkout";
          ci = "commit";
          pl = "pull";
          r = "reset";
          s = "status";
        };
        # diff-so-fancy = {
        #   enable = true;
        # };
        difftastic = {
          enable = true;
        };
      };


      lf = {
        enable = true;
        previewer = {
          # TODO idk how to use this, maybe switch on file --mime-type
          # source = (
            # pkgs.writeShellScript "pv.sh" ''
            #   #!/bin/sh
            #   case "$1" in
            #     *.
            #   esac
            # ''
          # );
        };
      };

      man = {
        enable = true;
        generateCaches = true;
      };


      # neovim = {
        # enable = true;

        # -- this doesn't find 'inputs' eventhou it's at the start of this file :(
        # package = inputs.neovim-nightly-overlay.packages.${pkgs.system}.default;
      # };

      # XXX: broken on current setup !!
      # You can enable X11 app support in Plasma settings,
      # but it will also pass keys to the window behind it which is not cool
      # rofi-wayland doesn't work either...
      # rofi = {
      #   enable = true;
      #   package = pkgs.rofi-wayland;
      #   pass = {
      #     # TODO: passmenu tries to run dmenu-wl, not rofi for me
      #     enable = true;
      #   };
      # };

      # ...this one does, but it looks kind of ugly
      tofi = {
        enable = true;
        settings = {
          font-size = 14;
          anchor = "center";
          border-color = "#e0c000";
          border-width = 5;
        };
      };

      skim = {
        enable = true;
        # changeDirWidgetCommand  = "fd ~ . --type d";
        # changeFileWidgetCommand = "fd ~ . --type f";
      };

      # XXX: idk how this should work, let's do it in syspkgs for now
      # texlive= {
      #   enable = true;
      # };

      translate-shell = {
        enable = true;
        settings = {
          hl = "cs";
          dictionary = true;
        };
      };
      
      tmux = {
        enable = true;
      };

      yt-dlp = {
        enable = true;
        settings = {
          embed-subs = true;
        };
      };

      zathura = {
        enable = true;
        extraConfig = ''
          set selection-clipboard clipboard
          set search-hadjust false
          set window-title-basename true
          set selection-notification false
          set database sqlite
          set scroll-step 80
          # set default-bg \#401008
          set default-bg \#505050
          set default-fg \#f9f5d7
          set zoom-step 5
        '';
      };

      zellij = {
        enable = true;
      };
      
      # I really don't know if this is a good idea to have like 5000 line config
      helix = {
        enable = true;
        extraPackages = with pkgs; [ # lsp servers
          idris2Packages.idris2Lsp
          marksman
          nil
          clang-tools
          lua-language-server
        ];
        ignores = [ ];
        settings = {
          theme = "gruvbox_light_hard";
          editor = {
            auto-format = false;   # because it always makes things worse
            auto-pairs = false;    # why would this even be helpful?
            auto-save = true;
            bufferline = "always"; # visible tabs in open files
            scrolloff = 5;
            statusline = {
              right = ["spinner" "diagnostics" "selections" "position" "position-percentage"];
            };
            cursor-shape = {
              insert = "bar";
            };
            soft-wrap = {
              enable = true;
              wrap-at-text-width = false;
              wrap-indicator = " ↪ ";
            };
            smart-tab = {
              enable = false; # "true" destroys non-initial tab indent
            };
            indent-guides = {
              render = true;
              character = "╎"; # Some characters that work well: "▏", "┆", "┊", "⸽"
              skip-levels = 0;
            };
            whitespace.render = {
              space = "none";
              newline = "none";
              tab = "all";
            };
            true-color = true;
          };

          keys.select = {
            #common to all 3 modes
            F6 = [":insert-output date -I"];
            F7 = ":reflow";
            C-h = "goto_line_start";
            C-l = "goto_line_end";
            C-s = "goto_first_nonwhitespace";
            C-S-O = ":config-open";
            C-S-R = ":config-reload";
            A-x = ["normal_mode" ":wq"];
            A-q = ["normal_mode" ":q!"];
            A-w = [":buffer-close"];
            esc = ["collapse_selection" "normal_mode"];

            #common to normal and select
            #-- use system clipboard (same as <Space>{y,P,p})
            d = ["yank_joined_to_clipboard" "delete_selection"];
            y = "yank_joined_to_clipboard";
            P = "paste_clipboard_before";
            p = "paste_clipboard_after";

            i = ["collapse_selection" "insert_mode"];
            a = ["collapse_selection" "append_mode"];
            "}" = "goto_next_buffer";
            "{" = "goto_previous_buffer";
            F5 = [":w" ":sh make >/dev/null"];

            #select only (none)
          };

          keys.normal = {
            #common to all 3 modes
            F6 = [":insert-output date -I"];
            F7 = ":reflow";
            C-h = "goto_line_start";
            C-l = "goto_line_end";
            C-s = "goto_first_nonwhitespace";
            C-S-O = ":config-open";
            C-S-R = ":config-reload";
            A-x = ["normal_mode" ":wq"];
            A-q = ["normal_mode" ":q!"];
            A-w = [":buffer-close"];
            esc = ["collapse_selection" "normal_mode"];

            #common to normal and select
            #-- use system clipboard (same as <Space>{y,P,p})
            d = ["yank_joined_to_clipboard" "delete_selection"];
            y = "yank_joined_to_clipboard";
            P = "paste_clipboard_before";
            p = "paste_clipboard_after";

            i = ["collapse_selection" "insert_mode"];
            a = ["collapse_selection" "append_mode"];
            "}" = "goto_next_buffer";
            "{" = "goto_previous_buffer";

            #specific to normal mode
            F5 = [":w" ":sh make >/dev/null"];
          };


          keys.insert = {
            #common to all 3 modes
            F6 = [":insert-output date -I"];
            F7 = ":reflow";
            C-h = "goto_line_start";
            C-l = "goto_line_end";
            C-s = "goto_first_nonwhitespace";
            C-S-O = ":config-open";
            C-S-R = ":config-reload";
            A-x = ["normal_mode" ":wq"];
            A-q = ["normal_mode" ":q!"];
            A-w = [":buffer-close"];
            esc = ["collapse_selection" "normal_mode"];

            # interesting idea to learn to type properly
            # backspace = []

            #common to normal and insert (none)

            #specific to insert mode
            F5 = ["normal_mode" ":w" ":sh make >/dev/null" "insert_mode"];

            "C-k" = {
              # todo: 1000 key shortcuts for digraphs like in vim
            };
          };
        };
      };

      vscode = {
        enable = true;
        package = pkgs.vscodium;
        # there aren't many extensions available, install them manually :/
        
        userSettings = {
          # don't be annoying
          "editor.acceptSuggestionOnEnter" = "off";
          "security.workspace.trust.enabled" = false;

          # make xkb caps.swapescape actually work
          "keyboard.dispatch" = "keyCode";

          # preference
          "workbench.colorTheme" = "Default Light Modern";
        };
      };


      firefox = {
        enable = true;
        profiles.default = {
          search = {
            default = "DuckDuckGo";

            # https://github.com/nix-community/home-manager/issues/3698
            force = true;
          };
          settings = {
            "browser.tabs.closeWindowWithLastTab" = false;
            "general.autoScroll" = true;
          };

          extensions = with pkgs.nur.repos.rycee.firefox-addons; [
            ublock-origin
            tridactyl
            bitwarden
            stylus
            tampermonkey
          ];
        };
      };
    };
    home.stateVersion = "24.05";
  };
}
