{pkgs, ...}: let
  home = ../../modules/home;
in {
  imports = [
    (home + "/common.nix")
  ];
}
