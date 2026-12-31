{ inputs, ... }:
let
  inherit (inputs) aurora home-manager self;
  inherit (aurora.inputs) apple-silicon nixpkgs;
  system = "aarch64-linux";
in
{
  flake.nixosConfigurations.macbook-m2 = nixpkgs.lib.nixosSystem {
    inherit system;
    modules = [
      apple-silicon.nixosModules.default
      aurora.nixosModules.default
      aurora.nixosModules.image
      aurora.nixosModules.installed
      self.modules.nixos.base
      self.modules.nixos.keyd
      self.modules.nixos.macbook-m2
    ];
  };

  flake.modules.nixos.macbook-m2 =
    { lib, ... }:
    {
      networking.hostName = "macbook-m2";
      aurora.update.flake = "/home/philip/nixos-config#macbook-m2";

      nixpkgs.overlays = [
        apple-silicon.overlays.default
        aurora.overlays.default
      ];
      nix.registry.nixpkgs.flake = lib.mkDefault nixpkgs;

      # This Mac boots via Aurora's GRUB and Stage 2 stack.
      boot.loader.systemd-boot.enable = lib.mkForce false;
      boot.loader.efi.canTouchEfiVariables = lib.mkForce false;

      # Use the shared Noctalia greeter on this already provisioned installation.
      services.displayManager.gdm.enable = false;
      aurora.gnomeInitialSetup.enable = false;
      aurora.sep.greeterFingerprint.enable = false;

      # Use Umbriel while Niri has to be built from source on this Mac.
      programs.niri.enable = lib.mkForce false;
      services.niri-autoselect-portal.enable = lib.mkForce false;

      # Preserve the primary group of the existing local account.
      users.users.philip.group = "philip";
      users.groups.philip = { };

      home-manager = {
        # Aurora tracks its own Nixpkgs; use the shared release for Home Manager.
        useGlobalPkgs = lib.mkForce false;
        extraSpecialArgs = {
          pkgs = self.lib.pkgsFor.${system};
          lib = import "${home-manager}/modules/lib/stdlib-extended.nix" inputs.nixpkgs.lib;
        };

        users.philip = {
          imports = with self.modules.homeManager; [
            base
            nixos
            aarch64
          ];

          home.stateVersion = "25.11";
          services.niri.configFile = ./niri.kdl;

          programs.umbriel.settings.output."eDP-1" = {
            scale = 2.0;
            layout.scrolling.default_extent_fraction = 0.8;
          };
        };
      };
    };
}
