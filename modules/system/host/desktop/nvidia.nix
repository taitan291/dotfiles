{config, ...}: {
  services.xserver.videoDrivers = ["nvidia"];

  hardware.nvidia = {
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    modesetting.enable = true;
    powerManagement.enable = false;
    open = true; # RTX 2070 (Turing 以降) は NVIDIA が推奨するオープン版カーネルモジュールを使う
    nvidiaSettings = true;
  };
}
