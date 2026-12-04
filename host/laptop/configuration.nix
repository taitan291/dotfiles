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

    (system + "/")
    (system + "/steam.nix")
    (system + "/laptop-sunshine/sunshine.nix")
    (system + "/laptop-sunshine/sunshine-module.nix")
  ];
  disabledModules = ["services/networking/sunshine.nix"];
}
