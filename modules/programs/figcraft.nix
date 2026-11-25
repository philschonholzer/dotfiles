{ inputs, ... }:
{
  flake.modules.homeManager.base =
    { lib, pkgs, ... }:
    {
      home.packages = lib.optional (inputs.artcraft.packages ? ${pkgs.stdenv.hostPlatform.system}) (
        pkgs.symlinkJoin {
          name = "figcraft-wrapped";
          paths = [ inputs.artcraft.packages.${pkgs.stdenv.hostPlatform.system}.figcraft ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          # rfd loads D-Bus dynamically to open the desktop portal's file picker.
          postBuild = lib.optionalString pkgs.stdenv.isLinux ''
            wrapProgram "$out/bin/figcraft" \
              --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ pkgs.dbus ]}"
          '';
        }
      );
    };
}
