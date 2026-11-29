{ ... }: {
  flake.modules.homeManager.base = { pkgs, ... }: {
    home.packages = [ pkgs.moonlight-qt ];
  };
}
