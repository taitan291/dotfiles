{pkgs, ...}: {
  home.packages = with pkgs; [
    discord
  ];

  xdg.configFile."discord/settings.json" = {
    force = true;
    text = ''
      {
        "SKIP_HOST_UPDATE": true
      }
    '';
  };
}
