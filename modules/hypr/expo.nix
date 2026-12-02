{
  inputs,
  pkgs,
  lib,
  ...
}: let
  hyprexpo = inputs.hyprexpo.packages.${pkgs.stdenv.hostPlatform.system}.hyprexpo;
in {
  wayland.windowManager.hyprland = {
    # home-manager が hl.plugin.load(...) を設定の先頭に出力する
    plugins = [hyprexpo];
    # ecosystem.enforce_permissions = true なので plugin のロードにも許可が必要
    extraConfig = ''
      hl.permission({
        binary = [[${lib.escapeRegex "${hyprexpo}/lib/libhyprexpo.so"}]],
        type = "plugin",
        mode = "allow",
      })
      ${builtins.readFile ./config/expo.lua}
    '';
  };
}
