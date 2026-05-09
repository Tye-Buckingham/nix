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
    pkgs = import nixpkgs {
      system = "x86_64-linux";
      config = {
        allowUnfree = true;
      };
    };
  in {
    isNormalUser = true;
    createHome = true;
    description = "${userConfig.fullName}";
    extraGroups = [
      "networkmanager"
      "wheel"
      "bluetooth"
      "docker"
    ];
    shell = pkgs."${userConfig.shell}";
  };

  mkHomeManager = {
    inputs,
    users,
  }: let
    pkgs-unstable = import inputs.nixpkgs-unstable {
      system = "x86_64-linux";
      config = {
        allowUnfree = true;
      };
    };
    pkgs = import inputs.nixpkgs {
      system = "x86_64-linux";
      config = {
        allowUnfree = true;
      };
    };
  in {
    extraSpecialArgs = {inherit inputs pkgs-unstable pkgs userConfig;};
    useUserPackages = true;
    useGlobalPkgs = true;
    users = lib.genAttrs users (name:
      import
      ../home-manager/profiles/${name}.nix);
  };
}
