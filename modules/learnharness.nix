{ lib, ... }:
let
  learnharness =
    {
      lib,
      appimageTools,
      fetchurl,
    }:
    let
      pname = "learnharness";
      version = "0.9.2";

      src = fetchurl {
        url = "https://github.com/amosblomqvist/learnharness/releases/download/v${version}/LearnHarness-${version}-x86_64.AppImage";
        hash = "sha256:f7754ed7c2f51ff036db34fe2855c21173b6d7c57d2fc91b14a8253548cce5ae";
      };

      appimageContents = appimageTools.extract { inherit pname version src; };
    in
    appimageTools.wrapType2 {
      inherit pname version src;

      extraInstallCommands = ''
        install -Dm444 ${appimageContents}/learnharness.desktop $out/share/applications/learnharness.desktop
        substituteInPlace $out/share/applications/learnharness.desktop \
          --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=${pname} %U'

        install -Dm444 ${appimageContents}/usr/share/icons/hicolor/512x512/apps/learnharness.png \
          $out/share/icons/hicolor/512x512/apps/learnharness.png
      '';

      meta = {
        description = "Agent harness for learning difficult things";
        homepage = "https://github.com/amosblomqvist/learnharness";
        license = lib.licenses.agpl3Only;
        sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
        platforms = [ "x86_64-linux" ];
        mainProgram = "learnharness";
      };
    };
in
{
  perSystem = { pkgs, system, ... }: {
    packages = lib.optionalAttrs (system == "x86_64-linux") {
      learnharness = pkgs.callPackage learnharness { };
    };
  };

  flake.nixosModules.learnharness =
    { pkgs, inputs, ... }:
    {
      environment.systemPackages = [
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.learnharness
      ];
    };
}
