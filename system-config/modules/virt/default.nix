{
  pkgs,
  lib,
  config,
  ...
}: {
  boot = {
    kernelModules = ["vfio_pci" "vfio" "vfio_iommu_type1"];
    kernelParams = ["video:efifb=off" "pcie_acs_override=downstream,multifunction"];
  };

  virtualisation.libvirtd = {
    enable = true;
    onBoot = "ignore";
    onShutdown = "shutdown";
    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = true;
      swtpm.enable = true;
    };
  };

  systemd.services = {
    libvirtd = {
      path = let
        env = pkgs.buildEnv {
          name = "qemu-hook-env";
          paths = with pkgs; [
            bash
            libvirt
            kmod
            systemd
            ripgrep
            sd
          ];
        };
      in [env];
      preStart = ''
        libvirtPath=/var/lib/libvirt
        systemConfig=/etc/nixos/system-config

        mkdir -p $libvirtPath/hooks
        mkdir -p $libvirtPath/bin
        mkdir -p $libvirtPath/vgabios

        ln -sf $systemConfig/modules/virt/qemu.bash $libvirtPath/hooks/qemu.bash
        ln -sf $systemConfig/modules/virt/vfio-startup.bash $libvirtPath/bin/vfio-startup.bash
        ln -sf $systemConfig/modules/virt/vfio-teardown.bash $libvirtPath/bin/vfio-teardown.bash
        ln -sf $systemConfig/hosts/${config.networking.hostName}/patched.rom $libvirtPath/vgabios/patched.rom

        chmod +x $libvirtPath/hooks/qemu.bash
        chmod +x $libvirtPath/bin/vfio-startup.bash
        chmod +x $libvirtPath/bin/vfio-teardown.bash

        ln -sf ${pkgs.pciutils}/bin/lspci $libvirtPath/bin/lspci
        ln -sf ${pkgs.gawk}/bin/gawk $libvirtPath/bin/awk
        ln -sf ${pkgs.lsof}/bin/lsof $libvirtPath/bin/lsof
        ln -sf ${pkgs.procps}/bin/pkill $libvirtPath/bin/pkill
        ln -sf ${pkgs.procps}/bin/pgrep $libvirtPath/bin/pgrep
      '';
    };

    "libvirt-nosleep@" = {
      description = "Preventing sleep while libvirt domain \"%i\" is running";
      serviceConfig = {
        Type = "simple";
        ExecStart = "/usr/bin/systemd-inhibit --what=sleep --why='Libvirt domain \"%i\" is running' --who=%U --mode=block sleep infinity";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    dnsmasq
    libguestfs
    lsof
    virt-manager
  ];

  hardware.enableRedistributableFirmware = lib.mkDefault true;
}
