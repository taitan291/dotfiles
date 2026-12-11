{pkgs, ...}: {
  programs.nixvim = {
    extraPlugins = [pkgs.typolog-nvim];
  };
}
