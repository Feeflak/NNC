{
  flake.homeModules.general =
    { lib, ... }:
    let
      lua = lib.generators.mkLuaInline;
      bind =
        keys: dispatcher: opts:
        {
          _args = [
            keys
            (lua dispatcher)
          ]
          ++ lib.optional (opts != { }) opts;
        };
      exec = keys: cmd: bind keys "hl.dsp.exec_cmd(${builtins.toJSON cmd})" { };

      workspaceKeys = [
        "A"
        "S"
        "D"
        "F"
        "J"
        "K"
        "L"
      ];
    in
    {
      wayland.windowManager.hyprland.enable = true;
      wayland.windowManager.hyprland.configType = "lua";
      services.hyprpolkitagent.enable = true;
      wayland.windowManager.hyprland.settings = {
        config = {
          cursor = {
            no_hardware_cursors = true;
            no_warps = false;
          };
          input.kb_layout = "pl";
          xwayland.force_zero_scaling = true;
          general = {
            gaps_in = 3;
            gaps_out = 3;
            border_size = 2;
            resize_on_border = true;
            allow_tearing = false;
            layout = "master";
          };
          decoration = {
            rounding = 2;
            active_opacity = 1.0;
            inactive_opacity = 0.9;
            shadow.enabled = true;
            blur.enabled = true;
          };
          animations.enabled = true;
        };

        layer_rule = {
          name = "noctalia";
          match.namespace = "noctalia-background-.*$";
          ignore_alpha = 0.5;
          blur = true;
          blur_popups = true;
        };

        on = [
          {
            _args = [
              "hyprland.start"
              (lua ''
                function()
                  hl.exec_cmd("noctalia")
                  hl.exec_cmd("waypaper --random")
                end'')
            ];
          }
        ];

        # stylix modifies the qt theme by the qtct by default
        env = {
          _args = [
            "QT_QPA_PLATFORMTHEME"
            "qt6ct"
          ];
        };

        curve = {
          _args = [
            "ease"
            {
              type = "bezier";
              points = [
                [
                  0.4
                  0.02
                ]
                [
                  0.21
                  1
                ]
              ];
            }
          ];
        };

        animation = [
          {
            leaf = "windows";
            enabled = true;
            speed = 3.5;
            bezier = "ease";
            style = "slide";
          }
          {
            leaf = "windowsOut";
            enabled = true;
            speed = 3.5;
            bezier = "ease";
            style = "slide";
          }
          {
            leaf = "border";
            enabled = true;
            speed = 6;
            bezier = "default";
          }
          {
            leaf = "fade";
            enabled = true;
            speed = 3;
            bezier = "ease";
          }
          {
            leaf = "workspaces";
            enabled = true;
            speed = 1;
            bezier = "ease";
          }
        ];

        bind = [
          (bind "SUPER + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
          (bind "SUPER + mouse:273" "hl.dsp.window.resize()" { mouse = true; })

          # Handle some multimedia key inputs
          (bind "XF86AudioRaiseVolume" ''hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+")'' {
            locked = true;
            repeating = true;
          })
          (bind "XF86AudioLowerVolume" ''hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-")'' {
            locked = true;
            repeating = true;
          })
          (bind "XF86AudioNext" ''hl.dsp.exec_cmd("playerctl next")'' { locked = true; })
          (bind "XF86AudioPause" ''hl.dsp.exec_cmd("playerctl play-pause")'' { locked = true; })
          (bind "XF86AudioPlay" ''hl.dsp.exec_cmd("playerctl play-pause")'' { locked = true; })
          (bind "XF86AudioPrev" ''hl.dsp.exec_cmd("playerctl previous")'' { locked = true; })
          (bind "XF86AudioMute" ''hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")'' {
            locked = true;
          })

          # Suspend on key *release* (+ short delay) so no keys are held when the
          # system sleeps; otherwise the bind can re-fire on resume and re-suspend.
          (bind "SUPER + CTRL + S" ''hl.dsp.exec_cmd("sleep 0.5 && systemctl suspend")'' {
            release = true;
          })

          (bind "SUPER + Space" ''hl.dsp.window.float({ action = "toggle" })'' { })
          (bind "SUPER + SHIFT + CTRL + Q" "hl.dsp.exit()" { })
          (bind "SUPER + SHIFT + C" "hl.dsp.window.close()" { })
          (exec "SUPER + CTRL + E" "shutdown now")
          (exec "SUPER + SHIFT + CTRL + R" "reboot")

          (exec "SUPER + H" "noctalia msg panel-toggle launcher")

          (exec "SUPER + G" "kitty")
          (exec "SUPER + X" "noctalia msg session lock")
          (exec "SUPER + V" "recording_tool vo")
          (exec "SUPER + T" "recording_tool rec-start")
          (exec "SUPER + SHIFT + T" "recording_tool rec-end")
          (exec "SUPER + O" "recording_tool shot-clipboard")
          (exec "SUPER + C" "recording_tool shot-save")
          (exec "Print" "grimblast copy area")

          (bind "SUPER + R" "hl.dsp.window.fullscreen()" { })
        ]
        ++ lib.concatLists (
          lib.imap1 (i: key: [
            (bind "SUPER + ${key}" "hl.dsp.focus({ workspace = ${toString i} })" { })
            (bind "SUPER + SHIFT + ${key}" "hl.dsp.window.move({ workspace = ${toString i} })" { })
          ]) workspaceKeys
        );
      };
    };
}
