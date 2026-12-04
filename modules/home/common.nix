{host, ...}: {
  home = {
    stateVersion = "26.11";
    homeDirectory = "/home/taitan";
    sessionVariables.EDITOR = "nvim";
    sessionVariables.BROWSER = "brave";
    # nixos-unstable が先行して 27.05 になり、home-manager master (26.11) と不一致で警告が出るため無効化
    # TODO: home-manager の release.json が 27.05 に上がったら削除する
    enableNixpkgsReleaseCheck = false;
  };

  imports = [
    ./xdg.nix
    ./starship.nix
    ./file-manager/yazi.nix
    ./git.nix
    ./shell/zsh.nix
    ./shell/utils.nix
  ];

  programs.home-manager.enable = true;
}
