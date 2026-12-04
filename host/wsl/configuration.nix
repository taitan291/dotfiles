{inputs, ...}: let
  common = ../../modules/system;
in {
  imports = [
    (common + "/wsl.nix")
    (common + "/system.nix")
    (common + "/users.nix")
    (common + "/environment.nix")
    (common + "/nix.nix")
    (common + "/overlays.nix")
  ];
}
