{ inputs, self, ... }: {
  perSystem =
    { system, pkgs, ... }:
    let
      oscheck =
        let
          osConfig =
            if pkgs.stdenvNoCC.hostPlatform.isDarwin then
              self.darwinConfigurations
            else
              self.nixosConfigurations;
        in
        osConfig."test@${system}".config.system.build.toplevel;
      # homecheck = self.legacyPackages.${system}.homeConfigurations.test.activationPackage;
      homecheck = self.homeConfigurations."test@${system}".activationPackage;
    in
    {
      checks = {
        os = oscheck;
        home = homecheck;
        default = if (inputs ? treefmt-nix) then self.checks.${system}.treefmt else homecheck;
      };
    };
}
