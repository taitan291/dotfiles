{
  pkgs,
  lib,
  inputs,
  host,
  ...
}: {
  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    configType = "lua";
    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    extraConfig = lib.mkMerge [
      (lib.mkBefore ''
        local mainMod = "SUPER"
      '')
      ''
        ${builtins.readFile ./settings.lua}
        ${builtins.readFile ./inputs.lua}
        ${builtins.readFile ./binds.lua}
        ${builtins.readFile ./layouts.lua}
        ${builtins.readFile ./animetions.lua}
        ${builtins.readFile ./monitor-${host}.lua}
      ''
    ];
  };
}
