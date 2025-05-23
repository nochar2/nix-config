{
  description = "Flake test";
  inputs = {
    # -- XXX: there is a broken upstream gxml dependency on unstable, temporarily
    # -- pinning to some older commit
    # nixpkgs.url          = "github:NixOS/nixpkgs/0c5cbd76d68070160825501229153d6e8ba3c962";
    nixpkgs-old.url      = "github:NixOS/nixpkgs/nixos-24.11";
    nixpkgs.url          = "github:NixOS/nixpkgs/nixos-25.05";
    # nixpkgs.url          = "github:NixOS/nixpkgs/nixos-unstable";
    # nixpkgs.url            = "git+https://github.com/NixOS/nixpkgs?shallow=1&ref=nixos-unstable";
    # nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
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
