{
  flake.homeModules.anl = {
    wayland.windowManager.hyprland.settings = {
      input = {
        sensitivity = 0;
        accel_profile = "flat";
      };
      monitor = [
        "eDP-1, 2880x1920@120, 0x0, 2, vrr, 1"
      ];
    };
  };
}
