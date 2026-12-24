{
  flake.nixosModules.fontsImport =
    { pkgs, ... }:
    let
      myLocalFonts = pkgs.runCommand "my-local-fonts" { } ''
        mkdir -p $out/share/fonts
        cp ${./fontFiles}/*.{ttf,otf} $out/share/fonts/

      '';
    in
    {
      fonts.packages = [
        pkgs.comic-neue
        pkgs.comic-mono
        myLocalFonts
      ];
    };
}
