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
      ${builtins.readFile ./config/settings.lua}
      ${builtins.readFile ./config/monitor.lua}
      ${builtins.readFile ./config/inputs.lua}
      ${builtins.readFile ./config/binds.lua}
      ${builtins.readFile ./config/layouts.lua}
      ${builtins.readFile ./config/animetions.lua}
    '';
  };
}
