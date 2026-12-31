# Home Manager aspects

Each home configuration imports `base` and its platform aspect:

| Platform | Platform aspect | Inherits |
| --- | --- | --- |
| NixOS | `nixos` | `linux` |
| macOS | `darwin` | No Linux settings |

`linux.nix` connects the `nixos` platform aspect to `linux`, so individual
hosts only need to import `nixos` alongside `base`.

In each feature file, put shared settings in `flake.modules.homeManager.base`
and Linux-only settings in `flake.modules.homeManager.linux`, rather than
guarding each setting with `isLinux`. Keep integration with the NixOS system
configuration in `nixos`.

Use `lib.mkDefault` for shared defaults that platform aspects need to override.
