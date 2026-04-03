{
  inputs,
  nixpkgs,
  nixpkgs-unstable,
  ...
}: let
  lib = nixpkgs.lib;
  user-helpers = import ../modules/users {inherit lib nixpkgs;};
in {
  # system config
  nixosConfigurations = {
    framework = nixpkgs.lib.nixosSystem {
      specialArgs = {inherit inputs nixpkgs nixpkgs-unstable user-helpers;};
      modules = [
        ./framework
        inputs.disko.nixosModules.disko
        inputs.sops-nix.nixosModules.sops
        inputs.home-manager.nixosModules.default
      ];
    };
  };
}
