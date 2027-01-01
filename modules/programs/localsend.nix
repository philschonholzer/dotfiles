{ ... }: {
  flake.modules.nixos.base = {
    programs.localsend.enable = true;
  };
}
