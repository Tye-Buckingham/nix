{
  lib,
  nixpkgs,
}: let
  system = "x86_64-linux";
in {
  mkUserCfg = {
    nixpkgs,
    name,
  }: let
    pkgs = nixpkgs.legacyPackages.${system};
    cfg = import ./${name}.nix;
  in {
    isNormalUser = true;
    createHome = true;
    description = "${cfg.fullName}";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs."${cfg.shell}";
  };

  mkHomeManager = {
    inputs,
    users,
  }: let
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
