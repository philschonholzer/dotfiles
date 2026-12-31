{ inputs, ... }: {
  imports = [
    inputs.agenix-rekey.flakeModule
  ];

  perSystem = { ... }: {
    agenix-rekey = {
      nixosConfigurations = {
        inherit (inputs.self.nixosConfigurations) beelink macbook-intel macbook-m2;
      };
      homeConfigurations = {
        inherit (inputs.self.homeConfigurations) darwin;
      };
    };
  };
}
