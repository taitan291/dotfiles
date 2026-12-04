{...}: let
  home = ../../modules/home;
in {
  imports = [
    (home + "/path.nix")
  ];
}
