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

        nativeBuildInputs = [
          pkgs.autoPatchelfHook
          pkgs.makeWrapper
        ];
        buildInputs = [
          pkgs.fontconfig
          pkgs.stdenv.cc.cc.lib
        ];
        dontBuild = true;
        # Preserve the upstream release binaries.
        dontStrip = true;

        installPhase = ''
          runHook preInstall

          mkdir -p "$out"
          cp -r bin share "$out/"
          substituteInPlace "$out/share/applications/greycard.desktop" \
            --replace-fail 'Exec=greycard-ui %f' "Exec=$out/bin/greycard-ui %f"

          runHook postInstall
        '';

        postFixup = ''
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
