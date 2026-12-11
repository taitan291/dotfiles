{pkgs, ...}: {
  programs.nixvim = {
    extraPlugins = with pkgs.vimPlugins; [
      accelerated-jk
    ];
    extraConfigLua = builtins.readFile ./config.lua;
  };
}
