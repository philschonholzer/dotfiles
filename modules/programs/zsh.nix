{ ... }: {
  flake.modules.homeManager.base = { pkgs, ... }: {
    home.packages = [ pkgs.time ];

    programs.zsh = {
      enable = true;

      initContent = ''
        # Case-insensitive completion
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
      '';

      syntaxHighlighting = {
        enable = true;
      };

      historySubstringSearch.enable = true;

      shellAliases = {
        time = "${pkgs.time}/bin/time";
        pn = "pnpm";
        p = "pnpm";
        mysql-proxy-apptiva = "cloud-sql-proxy kubernetes-283408:europe-west6:apptiva-mysql-8-common -p 3308";
        v = "c && vi .";
        nrs = "sudo nixos-rebuild switch --flake .#$HOST";
        lg = "lazygit";
        o = if pkgs.stdenv.hostPlatform.isDarwin then "open" else "xdg-open";
      };
    };
  };
}
