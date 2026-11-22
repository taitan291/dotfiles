{pkgs, ...}: {
  programs.claude-code = {
    enable = true;
    package = pkgs.claude-code;
  };

  # Claude Desktop (公式 Linux ビルド, overlay は modules/claude-desktop.nix)
  home.packages = [pkgs.claude-desktop];
}
