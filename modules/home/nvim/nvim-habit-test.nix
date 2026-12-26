{inputs, ...}: {
  programs.nixvim = {
    imports = [inputs.nvim-habit.nixvimModules.default];
    plugins.nvimhabit = {
      enable = true;
      image.enable = true;
      settings = {
        lang = "ja";
      };
    };
  };
}
