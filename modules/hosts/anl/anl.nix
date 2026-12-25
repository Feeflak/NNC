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

  flake-file.inputs.fw = {
    url = "github:NixOS/nixos-hardware/master";
  };
  imports = [
    inputs.home-manager.flakeModules.home-manager
  ];
  flake = {
    nixosConfigurations.anl = inputs.nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = with self.nixosModules; [
        music
        noctalia
        scal
        auto_mount
        cs
        # zig
        rust
        py
        c
        # js
        # asm
        # ocaml

        cad
        freecad
        resolve
        anl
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
        # nvidia
        networking
        secrets
        syncthing
        systemGeneral
        systemdBoot
      ];
    };

    nixosModules.anl =
      { pkgs, ... }:
      {
        services.flatpak.packages = [
          "io.ente.auth"
          "com.discordapp.Discord"
        ];
        imports = [
          inputs.fw.nixosModules.framework-amd-ai-300-series
          inputs.home-manager.nixosModules.default
        ];

        home-manager.users.f = {
          imports = with self.homeModules; [
            anl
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
        ];

        boot.initrd.kernelModules = [ "amdgpu" ];
        boot.kernelParams = [ "nvidia-drm.modeset=1" ];
        plymouthChase.logoHeight = 710; # 2880x1920
      };
  };
}
