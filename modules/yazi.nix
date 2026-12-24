{
  flake.homeModules.general = { pkgs, ... }:
    let
      gotoProject = pkgs.writeShellScript "yazi-goto-project" ''
        output=$(recording_tool 2>&1)
        project_path=$(printf '%s\n' "$output" | sed -n 's/.*project_path:"\([^"]*\)".*/\1/p' | head -n 1)
        [ -n "$project_path" ] || exit 1
        ya emit cd "$project_path"
      '';
    in
    {
      programs.yazi = {
        enable = true;
        enableFishIntegration = true;
        shellWrapperName = "yy";
        settings = {show-hidden = true;};
        keymap = {
          input.prepend_keymap = [
            {
              run = "rename";
              on = ["<F2>"];
            }
          ];
          mgr.prepend_keymap = [
            {
              on = ["g" "p"];
              run = "shell -- ${gotoProject}";
              desc = "Go to current recording_tool project";
            }
            {
              on = ["g" "d"];
              run = "cd ~/Downloads";
              desc = "Go to ~/Downloads";
            }
            {
              on = ["g" "r"];
              run = "cd ~/git";
              desc = "Go to ~/git";
            }
          ];
        };
      };
    };
}
