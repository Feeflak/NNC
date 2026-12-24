{ inputs, ... }:
{
  flake-file.inputs.nix-packages = {
    url = "github:DanielTallon/nix-packages";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.nixosModules.plymouth =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      # The logo is drawn 1:1 in pixels (no scaling), so it has to be sized for
      # each screen: 400 suits 1080p, set it per host for other resolutions.
      options.plymouthChase.logoHeight = lib.mkOption {
        type = lib.types.int;
        default = 400;
        description = "Height in pixels of the nixos-chase Plymouth logo.";
      };

      config.boot = {
        plymouth = {
          enable = true;
          theme = "nixos-chase";
          themePackages = [
            (inputs.nix-packages.packages.${pkgs.stdenv.hostPlatform.system}.plymouth-nixos-chase.override {
              settings = {
                height = config.plymouthChase.logoHeight;
                scheme = config.lib.stylix.colors;
              };
            })
          ];
        };

        # Enable "Silent boot"
        consoleLogLevel = 3;
        kernelParams = [
          "quiet"
          "rd.udev.log_level=3"
          "rd.systemd.show_status=auto"
        ];

        # Hide the OS choice for bootloaders.
        # Spam space when booting to show it anyway
        loader.timeout = 0;
      };
    };
}
