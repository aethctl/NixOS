{ config, ... }:

{
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics.enable = true;

  hardware.nvidia = {
    modesetting.enable = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;
    powerManagement = {
      enable = true;
      kernelSuspendNotifier = true;
    };
    moduleParams.nvidia.NVreg_TemporaryFilePath = "/var/tmp";
  };
}
