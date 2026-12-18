{
  description = "Moonlight Qt streaming client";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    self.submodules = true;
  };

  outputs =
    { self, nixpkgs }:
    let
      forLinux = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      packages = forLinux (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          moonlight-qt = pkgs.moonlight-qt.overrideAttrs {
            version = pkgs.lib.trim (builtins.readFile ./app/version.txt);
            src = self;
          };
        in
        {
          inherit moonlight-qt;
          default = moonlight-qt;
        }
      );

      devShells = forLinux (system: {
        default = nixpkgs.legacyPackages.${system}.mkShell {
          inputsFrom = [ self.packages.${system}.moonlight-qt ];
        };
      });
    };
}
