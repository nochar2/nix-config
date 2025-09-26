{ config
, lib
, pkgs
# , pkgs-old
, ...
# , options
# , specialArgs
# , modulesPath
# , _class
}:
{
  nix.settings = {
    extra-sandbox-paths = [ config.programs.ccache.cacheDir ];
  };
  programs = {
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
  nixpkgs = {
    config = {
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
}
