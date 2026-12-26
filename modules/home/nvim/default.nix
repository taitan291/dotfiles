{
  pkgs,
  host,
  lib,
  ...
}: {
  programs.nixvim = {
    enable = true;
    defaultEditor = false;
    viAlias = true;
    vimAlias = true;
    nixpkgs.source = pkgs.path;
    # nixos-unstable (27.05) と nixvim main (26.11) の不一致警告を無効化
    # TODO: nixvim の release が 27.05 に上がったら削除する
    version.enableNixpkgsReleaseCheck = false;
    filetype = {
      extension = {
        svelte = "svelte";
      };
    };
  };

  imports =
    [
      ./navigation
      ./utils
      ./ui
      ./lsp
      ./skk
      ./copilot
      ./typst
      ./options.nix
      ./completion.nix
      ./sengoku.nix
    ]
    ++ lib.optionals (host == "laptop") [
      ./nvim-habit-test.nix
    ];
}
