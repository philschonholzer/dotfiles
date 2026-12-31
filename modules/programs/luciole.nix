{ inputs, ... }:
{
  flake.modules.homeManager.linux =
    { lib, ... }:
    {
      imports = [ inputs.luciole.homeModules.default ];

      programs.luciole.enable = true;

      xdg.mimeApps.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";

      xdg.portal = {
        enable = true;
        config = lib.genAttrs [ "common" "umbriel" "niri" ] (_: {
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
        });
      };
    };

  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      services.gvfs.enable = true;
      xdg.portal.extraPortals = [ inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default ];
    };
}
