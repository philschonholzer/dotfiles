{ ... }: {
  flake.modules.nixos.base = {
    programs.localsend.enable = true;
  };

  flake.modules.homeManager.darwin = { pkgs, ... }: {
    home.packages = [ pkgs.localsend ];
  };
}
