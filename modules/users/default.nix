{
  lib,
  nixpkgs,
  userConfig
}: let
  system = "x86_64-linux";
in {
  mkUserCfg = {
    nixpkgs,
    name,
  }: let
    pkgs = nixpkgs.legacyPackages.${system};
  in {
    isNormalUser = true;
    createHome = true;
    description = "${userConfig.fullName}";
    extraGroups = [
      "networkmanager"
      "wheel"
      "bluetooth"
    ];
    shell = pkgs."${userConfig.shell}";
  };

  mkHomeManager = {
    inputs,
    users,
  }: let
    pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
    pkgs = inputs.nixpkgs.legacyPackages.${system};
  in {
    extraSpecialArgs = {inherit inputs pkgs-unstable pkgs userConfig;};
    useUserPackages = true;
    useGlobalPkgs = true;
    users = lib.genAttrs users (name:
      import
      ../home-manager/profiles/${name}.nix);
  };
}
