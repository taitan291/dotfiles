{pkgs, ...}: {
  home.packages = with pkgs; [
    fastfetch

    mission-center
    nwg-displays
    btop

    #anki
    #slack
    wine
    librsvg
    prismlauncher
    # vscode
    # codex
    bitwarden-desktop
    brave

    rskk-wayland

    tigervnc

    arduino-ide
  ];
}
