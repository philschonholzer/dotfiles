{ ... }: {
  flake.modules.homeManager.base =
    { ... }:
    let
      yubikeyIdentityFiles = [
        "${./ssh-keys/yubikey.pub}"
        "${./ssh-keys/yubikey-nfc.pub}"
      ];
    in
    {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;

        settings = {
          "github.com" = {
            HostName = "github.com";
            User = "git";
            IdentityFile = yubikeyIdentityFiles;
            IdentitiesOnly = true;
          };
          "ssh.bitbucket.org" = {
            HostName = "ssh.bitbucket.org";
            User = "git";
            IdentityFile = yubikeyIdentityFiles;
            IdentitiesOnly = true;
          };
          "codeberg.org" = {
            HostName = "codeberg.org";
            User = "git";
            IdentityFile = yubikeyIdentityFiles;
            IdentitiesOnly = true;
          };
          "phischer" = {
            HostName = "91.214.190.25";
            User = "debian";
            IdentityFile = yubikeyIdentityFiles;
            IdentitiesOnly = true;
            ForwardAgent = true;
          };
          "phischer-build" = {
            HostName = "193.108.54.25";
            User = "debian";
            IdentityFile = yubikeyIdentityFiles;
            IdentitiesOnly = true;
            ForwardAgent = true;
          };
          "macmini" = {
            HostName = "Philips-Mac-mini-2202.local";
            User = "philip";
            IdentityFile = "~/.ssh/id_ed25519_macmini";
            ForwardAgent = true;
            # No foot terminfo on the mac; pretend to be a plain
            # xterm-256color over SSH
            SetEnv.TERM = "xterm-256color";
          };
          "tools.apptiva.ch" = {
            HostName = "tools.apptiva.ch";
            User = "root";
            IdentityFile = "~/.ssh/tools-apptiva";
            ForwardAgent = true;
          };
          "*" = {
            AddKeysToAgent = "yes";
          };
        };
      };
    };
}
