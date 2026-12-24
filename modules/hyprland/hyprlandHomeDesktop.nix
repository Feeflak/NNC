{
  flake.homeModules.desktop = {
    wayland.windowManager.hyprland.settings = {
      exec-once = ["/home/f/docker/wakatime/wakapi" "aw-qt" "aw-watcher-afk" "aw-watcher-window" "aw-watcher-window-hyprland" "sudo docker ps"];
      input = {
        sensitivity = -.7;
        accel_profile = "flat";
      };
      monitor = [
        "DP-4, 3840x2160@165, 0x0, 1.5, bitdepth, 10, cm, hdr"
      ];
    };
  };
}
