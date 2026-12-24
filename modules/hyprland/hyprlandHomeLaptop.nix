{
  flake.homeModules.laptop = {
    wayland.windowManager.hyprland.settings = {
      config.input = {
        sensitivity = 0;
        accel_profile = "flat";
      };
      monitor = [
        {
          output = "eDP-1";
          mode = "1920x1080@240";
          position = "0x0";
          scale = 1;
        }
      ];
    };
  };
}
