{host, ...}: let
  rebuildFunc = ''
    rebuild() {
      local action="''${1:-switch}"
      local flake_path

      if [ "${host}" = "wsl" ]; then
        flake_path=".#wsl"
      else
        flake_path="/home/taitan/.config/nixos/.#${host}"
      fi

      nixos-rebuild "$action" --flake "$flake_path" --sudo
    }
  '';
in {
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    defaultKeymap = "viins";
    setOptions = [
      # コマンドの重複の削除、残さない
      "hist_ignore_dups"
      "hist_ignore_all_dups"

      # ミスしたときのういビームの停止
      "no_beep"
    ];
    initContent =
      (builtins.readFile ./zshrc.zsh)
      + "\nexport LC_MESSAGES=en_US.UTF-8\n"
      + rebuildFunc;
  };
  home = {
    shellAliases = {
      nd = "nix develop -c zsh";
    };
  };
}
