{ ... }: {
  flake.modules.nixos.base = {
    programs.localsend.enable = true;
  };

  flake.modules.nixos.arm64 = {
    # Flutter's ARM64 engine looks here instead of using fontconfig.
    # Remove once LocalSend uses an engine with the upstream fix.
    # https://github.com/NixOS/nixpkgs/issues/573374
    fonts.fontDir.enable = true;
    systemd.tmpfiles.rules = [
      "d /usr/share 0755 root root -"
      "L /usr/share/fonts - - - - /run/current-system/sw/share/X11/fonts"
    ];
  };
}
