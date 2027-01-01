{ inputs, ... }: {
  imports = [
    inputs.flake-parts.flakeModules.modules
  ];

  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];

  perSystem = { pkgs, ... }: {
    formatter = pkgs.nixfmt;

    devShells.default = pkgs.mkShell {
      name = "nixos-config";
      packages = with pkgs; [
        stylua
        nixfmt
        statix
        deadnix
        nix-output-monitor
      ];
    };
  };
}
