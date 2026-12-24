{ inputs, ... }:
{
  flake-file.inputs.nvf = {
    url = "github:NotAShelf/nvf";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  flake.nixosModules.nvf =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    let
      cfg = config.stylix.targets.nvf;
    in
    {
      programs.nvf = {
        enable = true;
        settings = {
          imports = [ ./_config/main.nix ];
          vim = {
            theme = {
              enable = true;
              name = cfg.plugin;
              base16-colors = {
                inherit (config.lib.stylix.colors.withHashtag)
                  base00
                  base01
                  base02
                  base03
                  base04
                  base05
                  base06
                  base07
                  base08
                  base09
                  base0A
                  base0B
                  base0C
                  base0D
                  base0E
                  base0F
                  ;
              };
              transparent = cfg.transparentBackground;
            };
            statusline = lib.mkIf (cfg.plugin == "base16") {
              lualine.setupOpts.options.theme = "base16";
            };
          };
        };
      };
      imports = [
        inputs.nvf.nixosModules.default
      ];
      environment.systemPackages = with pkgs; [
        neovide
      ];

      # The Stylix target still uses nvf's renamed lualine.theme option.
      # Keep its behaviour here using the new option until Stylix is updated.
      stylix.targets.nvf.enable = false;
    };
}
