{pkgs, ...}: let
  home = ../../modules/home;
in {
  home.sessionVariables.BROWSER = "brave";
  imports = [
    (home + "/common.nix")
  ];
}
