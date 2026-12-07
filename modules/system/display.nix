{
  config,
  lib,
  pkgs,
  inputs,
  host,
  ...
}: let
  hyprlandPkgs = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
in {
  imports = ["${inputs.uindows-themes}/greetd-uindows/module.nix"];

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

  services.uindows-greeter = {
    enable = true;
    user = "taitan";
  };

  services.greetd.settings =
    if host == "mac"
    then {
      initial_session = {
        user = "taitan";
        command = "${config.programs.hyprland.package}/bin/start-hyprland";
      };
    }
    else {};
  services.displayManager.autoLogin = {
    enable = host == "mac";
    user = "taitan";
  };
  services.displayManager.defaultSession =
    if host == "mac"
    then "hyprland"
    else null;

  services.displayManager.sddm = {
    enable = false;
    wayland.enable = true;
    theme = "sddm-uindows-theme";
    package = pkgs.kdePackages.sddm;
  };

  console.colors = [
    "fe9da6" # 0 背景
    "b3202d"
    "2f7d32"
    "8a6d00"
    "2b4c9a"
    "8e2d78"
    "1f6f78"
    "3b2a2c" # 7 通常の文字色
    "c9737c"
    "d32f3f"
    "3c9a40"
    "a88600"
    "3d63c0"
    "b03a96"
    "2a8a95"
    "1f1416"
  ];
  boot.kernelParams = ["vt.global_cursor_default=0"];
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
