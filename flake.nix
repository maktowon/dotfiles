{
  description = "maktowon's NixOS — system + dotfiles in one flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }:
    let
      # One entry per machine. To add a laptop: copy its generated
      # hardware-configuration.nix into nix/hosts/<name>/ and add a line here.
      hosts = {
        pc-nixos = {
          system = "x86_64-linux";
          user = "maktowon";
        };
      };

      mkHost = hostName: { system, user }:
        nixpkgs.lib.nixosSystem {
          inherit system;

          # Available to every module below as function arguments.
          specialArgs = { inherit hostName user self; };

          modules = [
            (./nix/hosts + "/${hostName}")
            ./nix/modules/nixos/base.nix
            ./nix/modules/nixos/desktop.nix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                extraSpecialArgs = { inherit hostName user; };
                # First switch would otherwise abort on the files stow left behind.
                backupFileExtension = "pre-hm";
                users.${user} = ./nix/modules/home;
              };
            }
          ];
        };
    in
    {
      nixosConfigurations = nixpkgs.lib.mapAttrs mkHost hosts;
    };
}
