{
  flake.homeModules.general = {
    wayland.windowManager.hyprland.enable = true;
    wayland.windowManager.hyprland.configType = "hyprlang";
    services.hyprpolkitagent.enable = true;
    wayland.windowManager.hyprland.settings = {
      cursor = {
        no_hardware_cursors = true;
        no_warps = false;
      };
      input.kb_layout = "pl";
      xwayland.force_zero_scaling = true;
      layerrule = [
        {
          name = "noctalia";
          "match:namespace" = "noctalia-background-.*$";
          ignore_alpha = 0.5;
          blur = true;
          blur_popups = true;
        }
      ];
      exec-once = [
        "noctalia"
        "Hypridle"
        "waypaper --random"
      ];

      bindm = [
        "Super, mouse:272, movewindow"
        "Super, mouse:273, resizewindow"
      ];
      # stylix modifies the qt theme by the qtct by default
      env = [
        "QT_QPA_PLATFORMTHEME,qt6ct"
      ];
      general = {
        gaps_in = 3;
        gaps_out = 3;
        border_size = 2;
        resize_on_border = true;
        allow_tearing = false;
        layout = "master";
      };
      # Handle some multimedia key inputs
      bindel = [
        ", XF86AudioRaiseVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"
        ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
      ];
      bindl = [
        ", XF86AudioNext,  exec, playerctl next"
        ", XF86AudioPause, exec, playerctl play-pause"
        ", XF86AudioPlay,  exec, playerctl play-pause"
        ", XF86AudioPrev,  exec, playerctl previous"
        ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
      ];
      decoration = {
        rounding = 2;
        active_opacity = 1.0;
        inactive_opacity = 0.9;
        shadow.enabled = true;
        blur.enabled = true;
      };

      animations = {
        enabled = true;
        bezier = "ease,0.4,0.02,0.21,1";
        animation = [
          "windows, 1, 3.5, ease, slide"
          "windowsOut, 1, 3.5, ease, slide"
          "border, 1, 6, default"
          "fade, 1, 3, ease"
          "workspaces, 1, 1, ease"
        ];
      };
      # Suspend on key *release* (+ short delay) so no keys are held when the
      # system sleeps; otherwise the bind can re-fire on resume and re-suspend.
      bindr = [
        "Super Control_L, S, exec, sleep 0.5 && systemctl suspend"
      ];
      bind = [
        "Super, Space, togglefloating,"
        "Super SHIFT Control_L, Q, exit,"
        "Super SHIFT, C, killactive,"
        "Super Control_L, E, exec,shutdown now"
        "Super SHIFT Control_L, R, exec, reboot"

        "SUPER, H, exec, noctalia msg panel-toggle launcher"

        "Super, G, exec, ghostty"
        # "Super, H, exec, rofi -show drun"
        "Super, X, exec, hyprlock"
        "Super, V, exec, recording_tool vo"
        "Super, T, exec, recording_tool rec-start"
        "Super SHIFT, T, exec, recording_tool rec-end"
        "Super, O, exec, recording_tool shot-clipboard"
        "Super, C, exec, recording_tool shot-save"
        ", Print, exec, grimblast copy area"

        "Super , R, fullscreen,"

        "Super, a , workspace, 1"
        "Super SHIFT, a, movetoworkspace, 1"

        "Super, s , workspace, 2"
        "Super SHIFT, s, movetoworkspace, 2"

        "Super, d , workspace, 3"
        "Super SHIFT, d, movetoworkspace, 3"

        "Super, f , workspace, 4"
        "Super SHIFT, f, movetoworkspace, 4"

        "Super,  j , workspace, 5"
        "Super SHIFT, j , movetoworkspace, 5"

        "Super, k , workspace, 6"
        "Super SHIFT, k , movetoworkspace, 6"

        "Super, l , workspace, 7"
        "Super SHIFT, l , movetoworkspace, 7"
      ];
    };
  };
}
