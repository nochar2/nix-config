{
  description = "Flake test";
  inputs = {
    # -- shallow clone is a bit faster
    nixpkgs.url        = "git+https://github.com/NixOS/nixpkgs?shallow=1&ref=nixos-25.05";
    # -- XXX(planify): there is a broken upstream gxml dependency on 25.05
    nixpkgs-old.url        = "git+https://github.com/NixOS/nixpkgs?shallow=1&ref=nixos-24.11";
    # nixpkgs.url          = "github:NixOS/nixpkgs/nixos-25.05";
    # nixpkgs-old.url      = "github:NixOS/nixpkgs/nixos-24.11";
  };
  outputs = {self, nixpkgs, nixpkgs-old}: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { pkgs-old = nixpkgs-old.legacyPackages.x86_64-linux; };
      modules = [
        ./configuration.nix
      ];
    };
  };
}
