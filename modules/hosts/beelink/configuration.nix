{ inputs, ... }:
let
  inherit (inputs) self nixpkgs;
in
{
  flake.nixosConfigurations.beelink = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      self.modules.nixos.beelink
      self.modules.nixos.base
    ];
  };

  flake.modules.nixos.beelink = {
    networking.hostName = "beelink";

    home-manager.users.philip = {
      imports = with self.modules.homeManager; [
        base
        nixos
        x86_64
        amd
      ];
      home.stateVersion = "25.05";

      programs.foot.settings.main.font = "JetBrainsMono Nerd Font Mono:size=12";

      services.niri = {
        configFile = ./niri.kdl;
      };
    };
  };
}
