{
  inputs,
  nixpkgs,
  nixpkgs-unstable,
  userConfig,
  ...
}: let
  lib = nixpkgs.lib;
  user-helpers = import ../modules/users {inherit lib nixpkgs userConfig;};
in {
  # system config
  nixosConfigurations = {
    framework = nixpkgs.lib.nixosSystem {
      specialArgs = {inherit inputs nixpkgs nixpkgs-unstable user-helpers userConfig;};
      modules = [
        ./framework
        inputs.disko.nixosModules.disko
        inputs.sops-nix.nixosModules.sops
        inputs.home-manager.nixosModules.default
      ];
    };
  };
}
