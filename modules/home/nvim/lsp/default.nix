{
  imports = [./keymaps.nix];

  programs.nixvim = {
    plugins = {
      typescript-tools.enable = true;
      lsp = {
        enable = true;
        servers = {
          nixd.enable = true; # Nix用
          lua_ls.enable = true; # Lua用
          pyright.enable = true; # Python用
          clangd.enable = true; # C/C++用
          gopls.enable = true; # Go用
          astro.enable = true; # Astro用
          svelte.enable = true; # svelte
          tailwindcss.enable = true; #tailwindcss

          # vscode-langservers-extracted
          html.enable = true;
          cssls.enable = true;
          jsonls.enable = true;
          eslint.enable = true;

          # rust-analyzer
          rust_analyzer = {
            enable = true;
            installCargo = false;
            installRustc = false;
            settings = {
              procMacro.ignored.leptos_macro = ["server"];
              cargo.features = ["csr"];
            };
          };

          emmet_ls = {
            enable = true;
            filetypes = ["svelte"];
          };
        };
        postConfig = builtins.readFile ./config.lua;
      };
    };
  };
}
