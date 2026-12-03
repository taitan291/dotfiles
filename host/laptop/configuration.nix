{
  networking.hostName = "laptop";
  boot.kernelParams = [
    "i915.force_probe=!7d55"
    "xe.force_probe=7d55"
  ];

  nixpkgs.overlays = [
    (import ../../modules/nixos/laptop-overlays.nix)
  ];

  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos
    ../../modules/nixos/steam.nix
    ../../modules/nixos/laptop-sunshine/sunshine.nix
    ../../modules/nixos/laptop-sunshine/sunshine-module.nix
  ];
  disabledModules = ["services/networking/sunshine.nix"];
}
