{
  pkgs,
  config,
  ...
}: {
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
          # Arduino用（arduino-ideが作るarduino-cliの設定を共有する）
          arduino_language_server = {
            enable = true;
            cmd = [
              "arduino-language-server"
              "-cli-config"
              "${config.home.homeDirectory}/.arduinoIDE/arduino-cli.yaml"
              "-cli"
              "${pkgs.arduino-cli}/bin/arduino-cli"
              "-clangd"
              "${pkgs.clang-tools}/bin/clangd"
              "-fqbn"
              "arduino:avr:uno"
            ];
            # semanticTokensを要求されると落ちるので無効化（nixvimの共通capabilitiesがlspconfigの既定を上書きするため）
            extraOptions.capabilities.__raw = ''
              vim.tbl_deep_extend(
                "force",
                vim.lsp.protocol.make_client_capabilities(),
                require("cmp_nvim_lsp").default_capabilities(),
                { textDocument = { semanticTokens = vim.NIL }, workspace = { semanticTokens = vim.NIL } }
              )
            '';
          };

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
