{pkgs, ...}: {
  home.sessionVariables.BROWSER = "brave";
  imports = [../../modules/home/common.nix];
}
