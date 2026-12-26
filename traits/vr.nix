{ pkgs, ... }:
{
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
}