{ ... }:
{
  flake.modules.homeManager.nixos =
    { pkgs, ... }:
    let
      kdriveLib = pkgs.writeShellScript "kdrive-lib" (builtins.readFile ./kdrive-lib.sh);

      mkLucioleScript = name: src: {
        "luciole/scripts/${name}" = {
          source = pkgs.writeShellScript name ''
            export PATH="${
              pkgs.lib.makeBinPath [
                pkgs.wl-clipboard
                pkgs.libnotify
                pkgs.curl
                pkgs.jq
              ]
            }:$PATH"
            export KDRIVE_LIB="${kdriveLib}"
            ${builtins.readFile src}
          '';
          executable = true;
        };
      };
    in
    {
      xdg.dataFile =
        (mkLucioleScript "Copy local relative path" ./01-copy-local-path.sh)
        // (mkLucioleScript "Copy internal kDrive link" ./02-share-kdrive-link.sh)
        // (mkLucioleScript "Copy kDrive link and path" ./03-copy-link-and-path.sh);
    };
}
