{...}: let
  home = ../../modules/home;
in {
  imports = [
    (home + "/common.nix")
    (home + "/packages.nix")
    (home + "/file.nix")
    (home + "/file-manager/thunar.nix")
    (home + "/ghostty.nix")
    (home + "/hypr")
    (home + "/fcitx5")
    (home + "/wofi.nix")
    (home + "/discord.nix")
    (home + "/wlogout")
    (home + "/time.nix")
    (home + "/claude.nix")
    (home + "/nvim")
    (home + "/emacs")

    (home + "/uindows.nix")
    (home + "/assistant-ui.nix")
    (home + "/battery-notify.nix")

    (home + "/sunshine.nix")
  ];
}
