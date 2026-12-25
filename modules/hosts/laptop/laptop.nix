{
  inputs,
  self,
  lib,
  ...
}:
{
  flake-file.inputs.home-manager = {
    url = lib.mkDefault "github:nix-community/home-manager/release-26.11";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  imports = [
    inputs.home-manager.flakeModules.home-manager
  ];
  flake = {
    nixosConfigurations.laptop = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = with self.nixosModules; [

        cad
        freecad
        ios
        auto_mount
        cs
        zig
        rust
        c
        js
        ocaml

        laptop
        hyprland
        audio
        bluetooth
        plymouth
        polkit
        sddm
        #plasma
        nvf
        gui
        #ctf
        # docker
        essentials
        flatpak
        zen
        learnharness
        steam
        fontsImport
        keyboardFlashing
        pog
        recording
        stylix
        terminalEnhancements
        # vm

        fUser
        nvidia
        networking
        secrets
        syncthing
        systemGeneral
        systemdBoot
        #grub
      ];
    };

    nixosModules.laptop =
      { pkgs, ... }:
      {
        services.flatpak.packages = [
          "io.ente.auth"
          "com.brave.Browser"
          "com.discordapp.Discord"
        ];
        imports = [
          inputs.home-manager.nixosModules.default
        ];

        home-manager.users.f = {
          imports = with self.homeModules; [
            laptop
            general
          ];
          home = {
            stateVersion = "25.11";
            username = "f";
            homeDirectory = "/home/f";
          };
        };
        home-manager.backupFileExtension = "home-managebak";

        environment.systemPackages = with pkgs; [
          unityhub
          blender
        ];

        boot.initrd.kernelModules = [ "amdgpu" ];
        boot.kernelParams = [ "nvidia-drm.modeset=1" ];
        plymouthChase.logoHeight = 400; # 1920x1080
      };
  };
}
