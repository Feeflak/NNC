{ lib, ... }:
let
  pog =
    {
      lib,
      appimageTools,
      fetchurl,
    }:
    let
      pname = "pog";
      version = "2.5.1";

      src = fetchurl {
        url = "https://github.com/JanLunge/jmk/releases/download/v${version}/POG-${version}-linux-x86_64.AppImage";
        hash = "sha256-o6Q0ezkiLgcUW1/Kzu2teSSZIfffeGcS6JeqkIhVn00=";
      };

      appimageContents = appimageTools.extract { inherit pname version src; };
    in
    appimageTools.wrapType2 {
      inherit pname version src;

      extraInstallCommands = ''
        install -Dm444 ${appimageContents}/pog.desktop $out/share/applications/pog.desktop
        substituteInPlace $out/share/applications/pog.desktop \
          --replace-fail 'Exec=AppRun --no-sandbox %U' 'Exec=${pname} %U'

        install -Dm444 ${appimageContents}/pog.png $out/share/icons/hicolor/512x512/apps/pog.png
      '';

      meta = {
        description = "POG: the configurator for keyboards running JMK firmware";
        homepage = "https://github.com/JanLunge/jmk";
        license = lib.licenses.asl20;
        sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
        platforms = [ "x86_64-linux" ];
        mainProgram = "pog";
      };
    };
in
{
  perSystem = { pkgs, system, ... }: {
    packages = lib.optionalAttrs (system == "x86_64-linux") {
      pog = pkgs.callPackage pog { };
    };
  };

  flake.nixosModules.pog =
    { pkgs, inputs, ... }:
    {
      environment.systemPackages = [
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.pog
      ];
    };
}
