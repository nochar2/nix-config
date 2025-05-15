{ config, pkgs }:
{
  nix.settings = {
    extra-sandbox-paths = [ config.programs.ccache.cacheDir ];
  };
}
