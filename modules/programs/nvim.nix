{ ... }: {
  flake.modules.homeManager.base = { pkgs, config, ... }: {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
      vimdiffAlias = true;
      withRuby = false;
      withPython3 = false;
      sideloadInitLua = true;
      extraWrapperArgs = [
        "--set"
        "MARKDOWN_PREVIEW_NVIM_PATH"
        "${pkgs.vimPlugins.markdown-preview-nvim}"
      ];
      extraLuaPackages = ps: [ ps.magick ];
      extraPackages = with pkgs; [
        nixfmt
        imagemagick
        websocat
        cargo
        lua
        lua-language-server
        github-cli
        stylua
        tinymist
        ghostscriptX
        marksman
        lsof
        tree-sitter
        statix
        nixd
      ];
    };

    xdg.configFile = {
      "nvim".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/nvim";
    };
  };
}
