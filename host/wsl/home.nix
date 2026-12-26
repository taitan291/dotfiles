{pkgs, ...}: let
  home = ../../modules/home;
in {
  imports = [
    (home + "/common.nix")
    (home + "/nvim")
    (home + "/assistant-ui.nix")
  ];
}
