{ ... }:
{
  flake.modules.homeManager.base =
    { pkgs, ... }:
    let
      gridcraft = pkgs.unstable.gridcraft;
    in
    {
      home.packages = [
        (pkgs.symlinkJoin {
          name = "gridcraft-wrapped";
          paths = [ gridcraft ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = ''
            # Match the port used by the GridCraft MCP server in opencode.nix.
            wrapProgram "$out/bin/gridcraft" --add-flags "--control 7980"

            desktopFile="$out/share/applications/ai.storyteller.gridcraft.desktop"
            cp --remove-destination \
              "${gridcraft}/share/applications/ai.storyteller.gridcraft.desktop" \
              "$desktopFile"
            substituteInPlace "$desktopFile" \
              --replace-fail 'Exec=gridcraft %F' "Exec=$out/bin/gridcraft %F" \
              --replace-fail 'TryExec=gridcraft' "TryExec=$out/bin/gridcraft"
          '';
        })
      ];
    };
}
