{
  modulesPath,
  pkgs,
  inputs,
  ...
}: {
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (import ./disko.nix {
      inherit inputs;
      device = "/dev/nvme0n1";
    })
    (import ../../modules/secrets {
      inherit pkgs inputs;
      defaultSopsFile = ../../modules/secrets/desktop.yaml;
    })

    ../../modules/default-no-server.nix
    ../../modules/des-wms/awesome.nix
    ../../modules/des-wms/hyprland.nix
    ../../modules/hardware/cpu/amd
    ../../modules/hardware/cpu/amd/pstate.nix
    ../../modules/hardware/cpu/amd/zenpower.nix
    # ../../modules/hardware/gpu/amd.nix
    ../../modules/hardware/gpu/nvidia.nix
    # ../../modules/hardware/laptop
    # ../../modules/hardware/laptop/hdd.nix
    # ../../modules/hardware/bluetooth.nix
    #../../modules/hardware/fingerprint.nix
    ../../modules/hardware/openrazer.nix
    ../../modules/hardware/openrgb.nix
    # (
    # 	import ../../modules/hardware/printing.nix {
    # 		ensurePrinters = [
    # 			{
    # 				name = "EPSON_XP-335";
    # 				deviceUri = "usb://EPSON/XP-332%20335%20Series?serial=573238503130333276&interface=1";
    # 				model = "epson-inkjet-printer-escpr/Epson-XP-332_335_Series-epson-escpr-en.ppd";
    # 				ppdOptions = {
    # 					PageSize = "A4";
    # 				};
    # 			}
    # 		];
    #
    # 		drivers = with pkgs; [ epson-escpr epsonscan2 ];
    # 	}
    # )
    ../../modules/hardware/ssd.nix
    ../../modules/users/root.nix
    ../../modules/users/tomm.nix
    ../../modules/virt
  ];

  nixpkgs.config.cudaCapabilities = ["7.5"];

  networking = {
    hostName = "desktop";
    firewall = let
      kdeConnectPorts = {
        from = 1714;
        to = 1764;
      };
      minecraftPort = 25565;
      cs2Port = 27015;
    in {
      allowedTCPPorts = [minecraftPort cs2Port];
      allowedUDPPorts = [minecraftPort cs2Port];
      allowedTCPPortRanges = [kdeConnectPorts];
      allowedUDPPortRanges = [kdeConnectPorts];
    };
  };

  system.stateVersion = "25.11";

  boot.kernelPackages = pkgs.linuxPackages_zen;
}
