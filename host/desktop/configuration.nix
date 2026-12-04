{...}: let
  system = ../../modules/system;
in {
  networking.hostName = "desktop";

  imports = [
    ./hardware-configuration.nix

    (system + "/")
    (system + "/desktop-nvidia.nix")
    (system + "/steam.nix")
  ];
}
