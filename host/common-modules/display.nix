{
  pkgs,
  inputs,
  ...
}: let
  hyprlandPkgs = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
in {
  services.xserver = {
    enable = true;
    displayManager.lightdm.enable = false;
    xkb = {
      layout = "jp";
      variant = "106";
      options = "ctrl:nocaps";
    };
  };

  services.libinput.enable = true;
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = false;
    theme = "sddm-uindows-theme";
    package = pkgs.kdePackages.sddm;
  };
  environment.systemPackages = with pkgs; [
    sddm-uindows-theme
  ];

  # hyprland.cachix.org のバイナリキャッシュを使うため flake の package を使う
  # (inputs.hyprland には nixpkgs を follows させないこと。ハッシュが変わりキャッシュに当たらなくなる)
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    package = hyprlandPkgs.hyprland;
    portalPackage = hyprlandPkgs.xdg-desktop-portal-hyprland;
  };
}
