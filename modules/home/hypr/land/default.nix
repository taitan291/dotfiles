{
  pkgs,
  inputs,
  host,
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
      ${builtins.readFile ./inputs.lua}
      ${builtins.readFile ./binds.lua}
      ${builtins.readFile ./layouts.lua}
      ${builtins.readFile ./animetions.lua}
      ${ if host == "laptop" then ''
       ${builtins.readFile ./monitor.lua}
      ''
      else if host == "desktiop" then ''
       ${builtins.readFile ./monitor.lua}
      ''
      else ""
      }
    '';
  };
}
