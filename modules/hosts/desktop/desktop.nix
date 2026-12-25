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
    nixosConfigurations.desktop = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = with self.nixosModules; [
        music
        ios
        tf2
        noctalia
        scal
        auto_mount
        cs
        zig
        rust
        py
        c
        js
        asm
        ocaml

        cad
        freecad
        resolve
        desktop
        hyprland
        audio
        bluetooth
        plymouth
        polkit
        sddm
        #plasma
        nvf
        gui
        # ctf
        docker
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
        vm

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

    nixosModules.desktop =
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
            desktop
            general
          ];
          home = {
            stateVersion = "25.05";

            username = "f";
            homeDirectory = "/home/f";
          };
        };
        home-manager.backupFileExtension = "home-managebak";

        # nvidia loaded in the initrd so Plymouth gets the 4K mode on the nvidia-driven monitor
        boot.initrd.kernelModules = [
          "amdgpu"
          "nvidia"
          "nvidia_modeset"
          "nvidia_uvm"
          "nvidia_drm"
        ];
        boot.kernelParams = [
          "nvidia-drm.modeset=1"
          "nvidia-drm.fbdev=1"
        ];
        plymouthChase.logoHeight = 800; # 3840x2160
      };
  };
}
