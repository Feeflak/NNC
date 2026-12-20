{
  flake.homeModules.general = {
    programs.git = {
      enable = true;
      settings.user = {
        name = "Feeflak";
        email = "137614590+Feeflak@users.noreply.github.com";
      };
    };

    xdg.configFile."secretspec/config.toml".text = ''
      [defaults]
      provider = "keyring"
      profile = "development"
    '';
  };
}
