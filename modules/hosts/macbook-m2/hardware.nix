{
  flake.modules.nixos.macbook-m2 =
    { lib, ... }:
    {
      # Installer-generated Aurora layout for this Mac.
      aurora.desktop = "gnome";
      system.stateVersion = lib.mkForce "26.05";

      aurora.imageLayout = lib.mkForce {
        rootUUID = "d535dd1a-76d4-46a9-8d68-f100aaf4ac30";
        bootUUID = "201d289f-fb70-4e8e-87e1-ac04a6c31f76";
        efiUUID = "7EA5-3AF5";
        perInstallDevices = true;
      };
    };
}
