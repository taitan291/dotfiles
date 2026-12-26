{...}: let
  system = ../../modules/system;
in {
  networking.hostName = "desktop";

  imports = [
    ./hardware-configuration.nix

    (system + "/host/desktop/nvidia.nix")
    (system + "/common/steam.nix")

    (system + "/common/i18n.nix")
    (system + "/common/users.nix")
    (system + "/common/fonts.nix")
    (system + "/common/boot.nix")
    (system + "/common/display.nix")
    (system + "/common/audio.nix")
    (system + "/common/bluetooth.nix")
    (system + "/common/services.nix")
    (system + "/common/udev.nix")
    (system + "/common/environment.nix")
    (system + "/common/nix.nix")
    (system + "/common/system.nix")
    (system + "/common/nix_ld.nix")
    (system + "/common/battery.nix")
    (system + "/common/overlays.nix")
    (system + "/common/graphics.nix")
    (system + "/common/networking.nix")
    (system + "/common/key.nix")
  ];
}
