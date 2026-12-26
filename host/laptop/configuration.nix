{...}: let
  system = ../../modules/system;
in {
  networking.hostName = "laptop";
  boot.kernelParams = [
    "i915.force_probe=!7d55"
    "xe.force_probe=7d55"
  ];

  nixpkgs.overlays = [
    (import ../../modules/system/host/laptop/overlays.nix)
  ];

  imports = [
    ./hardware-configuration.nix

    (system + "/common/steam.nix")
    (system + "/common/sunshine/sunshine.nix")
    (system + "/common/sunshine/sunshine-module.nix")
    (system + "/host/laptop/remote.nix")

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
    (system + "/common/vm.nix")
  ];
  disabledModules = ["services/networking/sunshine.nix"];
}
