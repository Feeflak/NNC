{
  flake.nixosModules.networking = { lib, ... }: {

    networking.hostName = "nixos"; # define your hostname.
    networking.networkmanager.enable = true;
    services.tailscale.enable = true;
    systemd.services.NetworkManager-wait-online.wantedBy = lib.mkForce [ ];
    networking.firewall = {
      enable = true;

      interfaces = lib.genAttrs [ "wlp13s0" "wlp194s0f0u1i3" ] (_: {
        allowedUDPPorts = [
          67
          53
        ];
        allowedTCPPorts = [
          53
          5173
        ];
      });
    };
  };
}
