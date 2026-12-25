{
  flake.nixosModules.gui =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        # signal-desktop
        gparted
        # firefox
        ghostty
        opencode
        # kdePackages.dolphin
      ];
    };
}
