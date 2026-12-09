{ ... }:
{
  flake.modules.homeManager.base =
    { lib, pkgs, ... }:
    let
      version = "0.14.0";
      platform = pkgs.stdenv.hostPlatform;
      releases = {
        x86_64-linux = {
          target = "x86_64-linux";
          sha256 = "1be9c485d68b42554e3bb144cdde087341676878b69840691db731e22b7d064c";
        };
        aarch64-linux = {
          target = "aarch64-linux";
          sha256 = "d8a07b03abbf8f734d4db5af81835d65deadb4a7a00a1a212b3f9b9d34a7cd62";
        };
        x86_64-darwin = {
          target = "x86_64-macos";
          sha256 = "054fc70a3ae7e436f2f482cc14747d348ac803c45391170bc6dbe662bbbb485d";
        };
        aarch64-darwin = {
          target = "aarch64-macos";
          sha256 = "7da389e9f9126d4c867b4cf1dcd85f4f9054b591632fd34bacbc56a91389bbcc";
        };
      };
      release = releases.${platform.system};
      runtimeLibraries = with pkgs; [
        libglvnd
        libheif
        libjxl
        libx11
        libxcb
        libxcursor
        libxi
        libxkbcommon
        libxrender
        vulkan-loader
        wayland
      ];
      greycard = pkgs.stdenv.mkDerivation {
        pname = "greycard";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://github.com/jessolmstead/greycard/releases/download/v${version}/greycard-${version}-${release.target}.tar.gz";
          inherit (release) sha256;
        };

        nativeBuildInputs = lib.optionals platform.isLinux [
          pkgs.autoPatchelfHook
          pkgs.makeWrapper
        ];
        buildInputs = lib.optionals platform.isLinux [
          pkgs.fontconfig
          pkgs.stdenv.cc.cc.lib
        ];
        dontBuild = true;
        # Preserve the signed macOS bundle and the upstream release binaries.
        dontStrip = true;
        dontPatchELF = platform.isDarwin;

        installPhase = ''
          runHook preInstall
        ''
        + lib.optionalString platform.isLinux ''
          mkdir -p "$out"
          cp -r bin share "$out/"
          substituteInPlace "$out/share/applications/greycard.desktop" \
            --replace-fail 'Exec=greycard-ui %f' "Exec=$out/bin/greycard-ui %f"
        ''
        + lib.optionalString platform.isDarwin ''
          mkdir -p "$out/Applications" "$out/bin"
          cp -r greycard.app "$out/Applications/"
          for executable in greycard greycard-ui; do
            ln -s "$out/Applications/greycard.app/Contents/MacOS/$executable" "$out/bin/$executable"
          done
        ''
        + ''
          runHook postInstall
        '';

        postFixup = lib.optionalString platform.isLinux ''
          # Slint, wgpu and the image decoders load these libraries dynamically.
          for executable in greycard greycard-ui; do
            wrapProgram "$out/bin/$executable" \
              --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath runtimeLibraries}"
          done
        '';

        meta = {
          description = "Raw photo editor with scene-referred color processing";
          homepage = "https://greycard.org";
          license = lib.licenses.gpl3Plus;
          platforms = builtins.attrNames releases;
          mainProgram = "greycard-ui";
        };
      };
    in
    {
      home.packages = lib.optional (builtins.hasAttr platform.system releases) greycard;
    };
}
