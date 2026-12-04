{
  networking.hostName = "desktop";

  imports = [
    ./hardware-configuration.nix
    ../../modules/system
    ../../modules/system/desktop-nvidia.nix
    ../../modules/system/steam.nix
  ];
}
