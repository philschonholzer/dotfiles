{ ... }: {
  flake.modules.homeManager.nixos = { pkgs, ... }: {
    home.packages = [ pkgs.ente-auth ];
  };
}
