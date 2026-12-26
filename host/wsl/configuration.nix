{inputs, ...}: let
  system = ../../modules/system;
in {
  imports = [
    (system + "/host/wsl/wsl.nix")
    (system + "/common/system.nix")
    (system + "/common/users.nix")
    (system + "/common/environment.nix")
    (system + "/common/nix.nix")
    (system + "/common/overlays.nix")
  ];
}
