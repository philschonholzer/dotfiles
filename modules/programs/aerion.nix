{ ... }:
{
  flake.modules.homeManager.base =
    { pkgs, ... }:
    {
      home.packages = [
        ((pkgs.unstable.aerion.override { withOAuth = true; }).overrideAttrs (old: {
          # Wails uses GtkFileChooserDialog, which bypasses the FileChooser portal.
          # Patch the vendored toolkit after buildGoModule has copied its dependencies.
          postConfigure = (old.postConfigure or "") + ''
            chmod -R u+w vendor/github.com/wailsapp/wails/v2/internal/frontend/desktop/linux
            patch -p1 -d vendor/github.com/wailsapp/wails/v2 < ${./aerion/native-file-chooser.patch}
          '';
          preFixup = (old.preFixup or "") + ''
            gappsWrapperArgs+=(--set GTK_USE_PORTAL 1)
          '';
        }))
      ];
    };
}
