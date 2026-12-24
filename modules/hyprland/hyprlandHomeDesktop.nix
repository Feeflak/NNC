{
  flake.homeModules.desktop =
    { lib, ... }:
    {
      wayland.windowManager.hyprland.settings = {
        on = [
          {
            _args = [
              "hyprland.start"
              (lib.generators.mkLuaInline ''
                function()
                  hl.exec_cmd("/home/f/docker/wakatime/wakapi")
                  hl.exec_cmd("aw-qt")
                  hl.exec_cmd("aw-watcher-afk")
                  hl.exec_cmd("aw-watcher-window")
                  hl.exec_cmd("aw-watcher-window-hyprland")
                  hl.exec_cmd("sudo docker ps")
                end'')
            ];
          }
        ];
        config.input = {
          sensitivity = -0.7;
          accel_profile = "flat";
        };
        monitor = [
          {
            output = "DP-4";
            mode = "3840x2160@165";
            position = "0x0";
            scale = 1.5;
            bitdepth = 10;
            cm = "hdr";
          }
        ];
      };
    };
}
