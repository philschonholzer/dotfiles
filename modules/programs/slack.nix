{ ... }:
{
  flake.modules.homeManager.x86_64 =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.slack ];
    };

  flake.modules.homeManager.aarch64 =
    { pkgs, ... }:
    {
      home.packages = [
        (pkgs.slacky.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            (pkgs.writeText "slacky-huddle-window.patch" ''
              diff --git a/src/session/external-links.ts b/src/session/external-links.ts
              --- a/src/session/external-links.ts
              +++ b/src/session/external-links.ts
              @@ -31,5 +31,17 @@
                     shell.openExternal(url)
                     return { action: 'deny' } // Deny Electron from opening new windows directly
                   }
              +    if (url === 'about:blank') {
              +      // Huddles need their opener to populate the blank window. A sandboxed
              +      // child of an unsandboxed opener loses that connection in Electron.
              +      return {
              +        action: 'allow',
              +        overrideBrowserWindowOptions: {
              +          webPreferences: {
              +            sandbox: contents.getLastWebPreferences().sandbox
              +          }
              +        }
              +      }
              +    }
                   return { action: 'allow' }
                 })
            '')
          ];
        }))
      ];
    };
}
