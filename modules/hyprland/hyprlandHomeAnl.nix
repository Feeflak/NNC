{
  flake.homeModules.anl = {
    wayland.windowManager.hyprland.settings = {
      config.input = {
        sensitivity = 0;
        accel_profile = "flat";
      };
      monitor = [
        {
          output = "eDP-1";
          mode = "2880x1920@120";
          position = "0x0";
          scale = 2;
          vrr = 1;
        }
      ];
    };
  };
}
