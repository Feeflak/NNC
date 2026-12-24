{
  flake.homeModules.general = { lib, ... }: {
    programs.kitty = {
      enable = true;
      settings = lib.mkForce {
        font_family = "FiraCode Nerd Font Mono";
        background_opacity = 1;
        background_blur = 1;
        paste_actions = "no-op";
        mouse_hide_wait = -1;
        shell = "fish --login --interactive";
        copy_on_select = "clipboard";
      };
      shellIntegration.enableFishIntegration = true;
    };
  };
}
