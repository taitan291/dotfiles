{pkgs, ...}: {
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "taitan291";
        email = "194503384+taitan291@users.noreply.github.com";
      };
    };
  };

  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "TaiTan291";
        email = "194503384+taitan291@users.noreply.github.com";
      };
    };
  };
  programs.ssh = {
    enable = true;
    matchBlocks."github.com" = {
      hostname = "github.com";
      user = "git";
      identityFile = "~/.ssh/id_ed25519";
      identitiesOnly = true;
    };
  };
  services.ssh-agent.enable = true;
  programs.gh = {
    enable = true;
    extensions = with pkgs; [gh-markdown-preview]; # オススメ
    settings = {
      editor = "nvim";
      git_protocol = "https";
    };
  };
}
