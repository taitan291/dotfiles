{inputs, ...}: let
  system = ../../modules/system;
in {
  imports = [
    (system + "/wsl.nix")
    (system + "/system.nix")
    (system + "/users.nix")
    (system + "/environment.nix")
    (system + "/nix.nix")
    (system + "/overlays.nix")
  ];
}
