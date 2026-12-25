{
  flake.nixosModules.cad = { pkgs, inputs, ... }: {
    environment.systemPackages = with pkgs; [
      kicad
      krita
      gimp3
      inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.orca-slicer
    ];
  };
}
