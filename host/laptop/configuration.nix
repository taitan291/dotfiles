{...}: let
  system = ../../modules/system;
in {
  networking.hostName = "laptop";
  boot.kernelParams = [
    "i915.force_probe=!7d55"
    "xe.force_probe=7d55"
  ];

  nixpkgs.overlays = [
    (import ../../modules/system/laptop-overlays.nix)
  ];

  imports = [
    ./hardware-configuration.nix

    (system + "/steam.nix")
    (system + "/laptop-sunshine/sunshine.nix")
    (system + "/laptop-sunshine/sunshine-module.nix")
    (system + "/laptop-remote.nix")

    (system + "/i18n.nix")
    (system + "/users.nix")
    (system + "/fonts.nix")
    (system + "/boot.nix")
    (system + "/display.nix")
    (system + "/audio.nix")
    (system + "/bluetooth.nix")
    (system + "/services.nix")
    (system + "/udev.nix")
    (system + "/environment.nix")
    (system + "/nix.nix")
    (system + "/system.nix")
    (system + "/nix_ld.nix")
    (system + "/battery.nix")
    (system + "/overlays.nix")
    (system + "/graphics.nix")
    (system + "/networking.nix")
    (system + "/key.nix")
  ];
  disabledModules = ["services/networking/sunshine.nix"];
}
