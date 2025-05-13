{
  description = "Flake test";
  inputs = {
    # nixpkgs.url          = "github:NixOS/nixpkgs/nixos-24.11";
    nixpkgs.url          = "github:NixOS/nixpkgs/nixos-unstable";
    # nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
  };
  outputs = {self, nixpkgs, ...}@inputs: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      # specialArgs = { pkgs-unstable = nixpkgs-unstable; };
      modules = [
        ./configuration.nix
      ];
    };
  };
}
