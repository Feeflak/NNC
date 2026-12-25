{ lib, ... }:
let
  freecad =
    {
      lib,
      appimageTools,
      fetchurl,
    }:
    let
      pname = "freecad";
      version = "26.3";

      src = fetchurl {
        url = "https://github.com/FreeCAD/FreeCAD/releases/download/${version}/FreeCAD_${version}-Linux-x86_64.AppImage";
        hash = "sha256:e2028091b1e4168ce75f62f49e9a6694932f7865911a712efed1368ee96c39b2";
      };

      appimageContents = appimageTools.extract { inherit pname version src; };
    in
    appimageTools.wrapType2 {
      inherit pname version src;

      # The AppImage's AppRun forces xcb, which renders unscaled under Hyprland's
      # xwayland.force_zero_scaling; prefer native Wayland instead.
      # Its bundled libglvnd only searches /usr/share/glvnd for EGL vendors, so
      # point it at the NixOS driver dir or OpenGL fails under Wayland.
      profile = ''
        export FREECAD_QT_QPA_PLATFORM="''${FREECAD_QT_QPA_PLATFORM:-wayland;xcb}"
        export __EGL_VENDOR_LIBRARY_DIRS="''${__EGL_VENDOR_LIBRARY_DIRS:-/run/opengl-driver/share/glvnd/egl_vendor.d}"
      '';

      extraInstallCommands = ''
        install -Dm444 ${appimageContents}/org.freecad.FreeCAD.desktop $out/share/applications/org.freecad.FreeCAD.desktop
        substituteInPlace $out/share/applications/org.freecad.FreeCAD.desktop \
          --replace-fail 'Exec=AppRun' 'Exec=${pname}'

        install -Dm444 ${appimageContents}/usr/share/icons/hicolor/scalable/apps/org.freecad.FreeCAD.svg \
          $out/share/icons/hicolor/scalable/apps/org.freecad.FreeCAD.svg
        install -Dm444 ${appimageContents}/usr/share/icons/hicolor/scalable/mimetypes/application-x-extension-fcstd.svg \
          $out/share/icons/hicolor/scalable/mimetypes/application-x-extension-fcstd.svg
        install -Dm444 ${appimageContents}/usr/share/mime/packages/org.freecad.FreeCAD.xml \
          $out/share/mime/packages/org.freecad.FreeCAD.xml
      '';

      meta = {
        description = "General purpose open-source 3D CAD/MCAD/CAx/CAE/PLM modeler";
        homepage = "https://www.freecad.org";
        license = lib.licenses.lgpl2Plus;
        sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
        platforms = [ "x86_64-linux" ];
        mainProgram = "freecad";
      };
    };
in
{
  perSystem = { pkgs, system, ... }: {
    packages = lib.optionalAttrs (system == "x86_64-linux") {
      freecad = pkgs.callPackage freecad { };
    };
  };

  flake.nixosModules.freecad =
    { pkgs, inputs, ... }:
    {
      environment.systemPackages = [
        inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.freecad
      ];
    };
}
