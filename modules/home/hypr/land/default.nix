{
  pkgs,
  inputs,
  ...
}: {
  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    configType = "lua";
    # hyprland.cachix.org のキャッシュに当てるため、NixOS 側と同じ flake の package を使う
    package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
    portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
    extraConfig = ''
      ${builtins.readFile ./settings.lua}
      ${builtins.readFile ./monitor.lua}
      ${builtins.readFile ./inputs.lua}
      ${builtins.readFile ./binds.lua}
      ${builtins.readFile ./layouts.lua}
      ${builtins.readFile ./animetions.lua}
    '';
  };
}
