/*
  Recreational Programs
*/
{ config, pkgs, lib, ... }:
{
  config = {
    boot.kernelPackages = lib.mkOverride 800 pkgs.linuxKernel.packages.linux_xanmod;

    environment.systemPackages = with pkgs; [
      gamemode # Set steam launch option to activate
      firefox # Sync should set up Catppuccin Macchiato theme for firefox and dark reader 
      scanmem
      ruffle
      lutris
      heroic
      r2modman
      pkgs.unstable.bottles
    ];

    programs.steam = {
      enable = true;
      package = pkgs.unstable.steam;
      remotePlay.openFirewall = true; # Opens ports for Steam Link / Remote Play
      dedicatedServer.openFirewall = true; # Open ports for dedicated server discovery
    };

    hardware.steam-hardware.enable = true;

    services.wivrn = {
      enable = true;
      openFirewall = true;
      autoStart = true;
      steam = {
        enable = true; 
        importOXRRuntimes = true;
      };
      highPriority = true;
      package = pkgs.unstable.wivrn.override { cudaSupport = true; };
    };

    environment.etc."nvidia/nvidia-application-profiles-rc.d/50-wivrn.json".text = builtins.toJSON {
      rules = [
        {
          pattern = { feature = "procname"; matches = "wivrn-server"; };
          profile = "NoCudaPerfLimit";
        }
      ];
      profiles = [
        {
          name = "NoCudaPerfLimit";
          settings = [ { key = "CudaNoStablePerfLimit"; value = true; } ];
        }
      ];
    };

    environment.sessionVariables = {
      PRESSURE_VESSEL_IMPORT_OPENXR_1_RUNTIMES = "1";
      PRESSURE_VESSEL_FILESYSTEMS_RW = "/run/user/1000/wivrn";
      OXR_RECENTER_STAGE = "1";
    };

    # Required by heroic 2.18.1
    nixpkgs.config.permittedInsecurePackages = [
      "electron-36.9.5"
    ];

    services.zerotierone.enable = true;

    programs.gamescope.enable = true;
  };
}


