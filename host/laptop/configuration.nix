{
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
    ../../modules/system
    ../../modules/system/steam.nix
    ../../modules/system/laptop-sunshine/sunshine.nix
    ../../modules/system/laptop-sunshine/sunshine-module.nix
  ];
  disabledModules = ["services/networking/sunshine.nix"];
}
