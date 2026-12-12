{ config, pkgs, lib, modulesPath, ... }:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  config =
    let
      user-image = ./icons/stele.jpg;
      tflight4 = config.boot.kernelPackages.callPackage ../pkgs/tflight4 { };
    in
    {
      networking.hostName = "stele";

      # Set profile images
      system.activationScripts.setUserImages.text = ''
        cp -f ${user-image} /var/lib/AccountsService/icons/sevi
      '';

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

      boot.initrd.availableKernelModules = [ "xhci_pci" "ahci" "usb_storage" "sd_mod" "sr_mod" ];
      boot.initrd.kernelModules = [ ];
      boot.kernelModules = [ "kvm-intel" "hid-tflight4" ];
      boot.extraModulePackages = [ tflight4 ];
      # boot.extraModprobeConfig = ''options hid-tflight4 throttle_seesaw_extra_axis=1'';

      hardware.graphics =
        let
          graphicsDrivers = with pkgs; [
            libva
            libvdpau
            libvdpau-va-gl
            nvidia-vaapi-driver
          ];
        in
        {
          enable = true;
          enable32Bit = true;
          extraPackages = graphicsDrivers;
          extraPackages32 = graphicsDrivers;
        };
      environment.sessionVariables.NIXOS_OZONE_WL = "1";

      environment.systemPackages = with pkgs; [
        nvitop
        libva-utils
        vdpauinfo
        #(unstable.llama-cpp.override { cudaSupport = true; cudaPackages = unstable.cudaPackages; })
      ];

      # Load nvidia driver for Xorg and Wayland
      services.xserver.videoDrivers = [ "nvidia" ];

      hardware.nvidia = {
        videoAcceleration = true;
        open = true;
      };

      hardware.nvidia-container-toolkit.enable = true;

      fileSystems."/" =
        {
          device = "/dev/disk/by-label/nixos";
          fsType = "ext4";
        };

      fileSystems."/storage" =
        {
          device = "/dev/disk/by-label/storage";
          fsType = "ext4";
        };

      fileSystems."/boot" =
        {
          device = "/dev/disk/by-label/boot";
          fsType = "vfat";
        };

      boot.supportedFilesystems = [ "ntfs" ];

      hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

      nixpkgs.config.cudaSupport = true;

      nix.settings = {
        substituters = [
          "https://cache.nixos.org/"
          "https://cache.nixos-cuda.org/"
        ];
        trusted-public-keys = [
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        ];
      };
    };
}
