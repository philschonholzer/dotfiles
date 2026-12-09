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
          postBuild = lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
            # rfd loads D-Bus dynamically to open the desktop portal's file picker.
            wrapProgram "$out/bin/figcraft" \
              --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ pkgs.dbus ]}"

            # Match the port used by the FigCraft MCP server in opencode.nix.
            desktopFile="$out/share/applications/ai.storyteller.figcraft.desktop"
            cp --remove-destination \
              "${
                inputs.artcraft.packages.${pkgs.stdenv.hostPlatform.system}.figcraft
              }/share/applications/ai.storyteller.figcraft.desktop" \
              "$desktopFile"
            substituteInPlace "$desktopFile" \
              --replace-fail 'Exec=figcraft %U' "Exec=$out/bin/figcraft --control 7979 %U"
          '';
        }
      );
    };
}
