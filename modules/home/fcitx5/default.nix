{
  xdg.configFile = {
    # Fcitx5 reads these files from ~/.config/fcitx5.
    "fcitx5/config".source = ./fcitx5.conf;
    "fcitx5/conf/skk.conf".source = ./conf/skk.conf;
    # fcitx5 は終了時に profile を書き戻すため、宣言的に固定する。
    # Items/0 (keyboard-us) が「無効」時の IM になるので、fcitx5-remote -c で skk をオフにできる。
    "fcitx5/profile" = {
      force = true;
      text = ''
        [Groups/0]
        Name=Default
        Default Layout=us
        DefaultIM=skk

        [Groups/0/Items/0]
        Name=keyboard-us
        Layout=

        [Groups/0/Items/1]
        Name=skk
        Layout=

        [GroupOrder]
        0=Default
      '';
    };
  };

  # Lua extensions are loaded from ~/.local/share/fcitx5, rather than the
  # configuration directory.
  xdg.dataFile."fcitx5/lua/imeapi/extensions/skk_config.lua".source = ./config.lua;
}
