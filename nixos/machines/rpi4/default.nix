{
  pkgs,
  modulesPath,
  inputs,
  ...
}:

let
  mediapath = "/srv/media";
in
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    inputs.nixos-hardware.nixosModules.raspberry-pi-4
  ];

  module = {
    emulate = {
      enable = true;
      platforms = [ "x86_64-linux" ];
    };
    networking = {
      enable = true;
      nftables.enable = true;
    };
    openssh.enable = true;
    screen.enable = true;
    avahi.enable = true;
    users = {
      enable = true;
      home-manager = true;
      users.tux.enable = true;
      extraGroups = [ "media" ];
    };
  };

  services.transmission = {
    enable = true;
    package = pkgs.transmission_4;
    openRPCPort = true;
    settings = {
      rpc-port = 9091;
      rpc-bind-address = "0.0.0.0";
      rpc-whitelist = "192.168.0.*";
      rpc-authentication-required = true;
      rpc-username = "your_username";
      rpc-password = "your_password";
    };
  };

  services.slskd = {
    enable = true;
    environmentFile = "/etc/secret/slskd.env";
    openFirewall = true;
    domain = null;
    settings = {
      shares = {
        directories = [
          "${mediapath}/music"
        ];
      };
      web = {
        port = 5030;
      };
    };
  };

  systemd.services.systemd-tmpfiles-setup.unitConfig.RequiresMountsFor = [
    mediapath
  ];

  systemd.tmpfiles.rules = [
    "d ${mediapath} 2775 root media - -"
  ];

  fileSystems.${mediapath} = {
    device = "/dev/disk/by-label/MEDIA";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  users = {
    groups = {
      media = {
        gid = 1001;
      };
    };
    users = {
      transmission.extraGroups = [ "media" ];
      slskd.extraGroups = [ "media" ];
      jellyfin.extraGroups = [ "media" ];
    };
  };
  systemd.services.transmission.serviceConfig.BindPaths = [ mediapath ];

  networking = {
    useNetworkd = true;
    wireless = {
      enable = true;
      networks."Bruno_5G".psk = "13031991";
    };
    firewall.allowedTCPPorts = [ 5030 ];
  };

  services.jellyfin = {
    enable = true;
    openFirewall = true;
  };

  services.syncthing = {
    enable = true;
    group = "media";
    openDefaultPorts = true;
  };

  security.rtkit.enable = true;

  hardware = {
    deviceTree.enable = true;
    raspberry-pi."4" = {
      pwm0.enable = true;
      leds = {
        pwr.disable = true;
        act.disable = true;
      };
    };
  };

  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.loader.timeout = 0;
  boot.kernelParams = [ "quiet" ];
  boot.initrd.availableKernelModules = [ "xhci_pci" ];
  fileSystems."/" = {
    device = "/dev/disk/by-uuid/44444444-4444-4444-8888-888888888888";
    fsType = "ext4";
  };
}
