{
  pkgs,
  host,
  ...
}: {
  boot.loader = {
    timeout =
      if host == "mac"
      then 1
      else 60;
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot";
    };
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
      useOSProber = host != "mac";
      configurationLimit = 5;
    };
  };
  # boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.plymouth = {
    enable = true;
    theme = "plymouth-uindows-theme";
    themePackages = [
      pkgs.plymouth-uindows-theme
    ];
  };

  boot.consoleLogLevel = 0;
  boot.kernelParams = [
    "quiet"
    "splash"

    "loglevel=3"
    "rd.systemd.show_status=false"
    "rd.udev.log_level=3"
    "udev.log_priority=3"
  ];
  boot.kernel.sysctl = {
    "vm.swappiness" = 120;
    "vm.page-cluster" = 0;
  };
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };
}
