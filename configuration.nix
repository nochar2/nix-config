# STILL_MANUAL: adding Home Manager repo

# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, ... }:

{
  imports = [ # Include the results of the hardware scan.
    ./hardware-configuration.nix
    <home-manager/nixos>
  ];

  # --------------
  #  BOOTLOADER
  # --------------

  boot = {
    blacklistedKernelModules = [ "psmouse" ];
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
  };

  # ------------
  #  NETWORK
  # ------------
  networking = {
    hostName = "din";
    # Enable networking
    networkmanager.enable = true;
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

  services = {
    openssh = { 
      enable = true; 
    };

    displayManager = {
      # Enable automatic login for the user.
      autoLogin = {
        enable = true;
        user = "karel";
      };
    };

    # Enable the X11 windowing system.
    # You can disable this if you're only using the Wayland session.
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
  #  NIXPKGS
  # -------------------
  nixpkgs.config = {
    # Allow unfree packages
    allowUnfree = true;
  };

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
  };


  # -------------
  #  USERS 
  # -------------
  users.users.karel = {
    isNormalUser = true;
    description = "karel";
    extraGroups = [ "networkmanager" "wheel" ];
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
    	vim neovim helix                                                                    
    	curl wget htop aria2                                                            
    	#sddm                                                                      
      lynx         
      sxiv
      git subversion rsync
      pass
      fzf ripgrep
      nil # LSP servers
      lf ueberzug
      lean4 elan
      translate-shell
      tree
      obsidian
      
      # TODO: install make and other utils
    ];
  };


  # ----------------------------------------------------- #
  #               HOME MANAGER                            
  # ------------------------------------------------------#

  # NOTE: idk what the pkgs config lib means

  home-manager.backupFileExtension = "nixbak";
  home-manager.users.karel = { pkgs, config, lib, ... } : {
    nixpkgs.config.allowUnfree = true;
    
    home.packages = [ pkgs.firefox ];

    # install Nix user repo
    nixpkgs.config.packageOverrides = pkgs: {
      nur = import (builtins.fetchTarball "https://github.com/nix-community/NUR/archive/master.tar.gz") {
        inherit pkgs;
      };
    };

    xdg.userDirs = {
      enable = true;
      createDirectories = true;
      documents = "${config.home.homeDirectory}/dox";
      download = "${config.home.homeDirectory}/dl";
      music = "${config.home.homeDirectory}/mus";
      pictures = "${config.home.homeDirectory}/pix";
      videos = "${config.home.homeDirectory}/vid";
    };

    programs = {

      alacritty = {
        enable = true;
      };
      bun = {
        enable = true;
      };
      bash = {
        enable = true;
        historyControl = ["ignoredups"];
        
        shellAliases = {
          ".."     = "cd ..";
          "..."    = "cd ...";
          "...."   = "cd ....";
          "....."  = "cd .....";
          "......" = "cd ......";
          "e" = "$EDITOR";
          "sl" = "ls";

          # open-file-somehow == custom xdg-open alternative
          "f"   = "fd . .     --type file | fzf | xargs open-file-somehow";
          "ff"  = "fd . $HOME --type file | fzf | xargs open-file-somehow";
          "fff" = "fd . /     --type file | fzf | xargs open-file-somehow";
          "l" = "ls";
          "ll" = "ls -l";
          "g" = "git";
          "h" = "htop";
          "mk" = "make";
        };
        shellOptions = [
          "histappend"
          "autocd"
          "cdspell"
        ];
      };

      btop = {
        enable = true;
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

      

      rofi = {
        enable = true;
        # XXX: there is broken input in rofi
        # package = pkgs.rofi-wayland;
        package = pkgs.wofi;

        pass = {
          enable = true;          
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
        ignores = [ ];
        settings = {
          theme = "acme";
          editor = {
            auto-save = true;
            scrolloff = 5;
            auto-format = false;   # because it always makes things worse
            bufferline = "always"; # visible tabs in open files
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
          };
        };
      };

      vscode = {
        enable = true;
        package = pkgs.vscodium;
        # there aren't many extensions available, install them manually :/
      };


      firefox = {
        enable = true;
        profiles.default = {
          search = {
            default = "DuckDuckGo";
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
