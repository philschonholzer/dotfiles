{ ... }: {
  flake.modules.homeManager.base = { ... }: {
    programs.git = {
      enable = true;
      ignores = [
        "*~"
        ".DS_Store"
        "/.direnv"
      ];
      settings = {
        user = {
          email = "philip.schoenholzer@apptiva.ch";
          name = "Philip Schönholzer";
        };
        core = { };
        url."git@github.com:".insteadOf = "https://github.com/";
        pull = {
          rebase = true;
        };
        rebase = {
          autoStash = true;
        };
        init = {
          defaultBranch = "main";
        };
      };
      lfs.enable = true;
    };

    programs.delta = {
      enable = true;
      enableGitIntegration = true;
    };
  };
}
