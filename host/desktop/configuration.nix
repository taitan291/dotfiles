{
  networking.hostName = "desktop";

  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
    ../../modules/nixos/desktop-nvidia.nix
    ../../modules/nixos/steam.nix
  ];
}
