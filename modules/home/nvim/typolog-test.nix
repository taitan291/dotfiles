{inputs, ...}: {
  programs.nixvim = {
    imports = [inputs.typolog-nvim.nixvimModules.default];
    plugins.typolog = {
      enable = true;
      image.enable = true;
      settings = {
        lang = "ja";
      };
    };
  };
}
