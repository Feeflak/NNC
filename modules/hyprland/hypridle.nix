{
  flake.homeModules.general = {
    services.hypridle.enable = true;
    services.hypridle.settings = {
      general = {
        after_sleep_cmd = ''hyprctl dispatch 'hl.dsp.dpms({ action = "on" })' '';
        before_sleep_cmd = "loginctl lock-session"; # lock before suspend.
        ignore_dbus_inhibit = false;
        lock_cmd = "noctalia msg session lock";
      };

      listener = [
        {
          timeout = 300;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 45; # 2.5min.
          on-timeout = ''hyprctl dispatch 'hl.dsp.dpms({ action = "off" })' ''; # screen off when timeout has passed
          on-resume = ''hyprctl dispatch 'hl.dsp.dpms({ action = "on" })' && brightnessctl -r''; # screen on when activity is detected after timeout has fired.
        }
      ];
    };
  };
}
