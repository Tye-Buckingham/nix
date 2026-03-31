{
  lib,
  pkgs,
}: {
  mkUserCfg = {
    pkgs,
    name,
  }: let
    cfg = import ./${name}.nix;
  in {
    isNormalUser = true;
    createHome = true;
    description = "${cfg.fullName}";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
  };

  mkHomeManager = {
    inputs,
    users,
  }: let
    system = "x86_64-linux";
    pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
    pkgs = inputs.nixpkgs.legacyPackages.${system};
  in {
    extraSpecialArgs = {inherit inputs pkgs-unstable pkgs;};
    useUserPackages = true;
    useGlobalPkgs = true;
    users = lib.genAttrs users (name:
      import
      ../home-manager/profiles/${name}.nix);
  };
}
