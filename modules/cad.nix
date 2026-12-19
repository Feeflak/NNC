{
  flake.nixosModules.cad = { pkgs, inputs, ... }: {
    environment.systemPackages = with pkgs; [
      kicad
      krita
      inputs.nixpkgs-unstable.legacyPackages.${pkgs.system}.orca-slicer
    ];
  };
}
