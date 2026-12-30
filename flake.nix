{
  description = "Fart Hotel, an Android game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        fart-hotel = pkgs.callPackage ./package.nix { };
        default = fart-hotel;
      };

      overlays.default = final: _prev: {
        fart-hotel = final.callPackage ./package.nix { };
      };

      # programs.fart-hotel.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./fart-hotel} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}
