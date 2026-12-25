{
  inputs,
  pkgs,
  lib,
  ...
}: let
  hyprexpo = pkgs.callPackage "${inputs.hyprexpo}/default.nix" {};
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
      ${builtins.readFile ./config.lua}
    '';
  };
}
