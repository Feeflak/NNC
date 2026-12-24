{
  flake.homeModules.general = {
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
      };
    };
  };
}
