{
  # laptop 専用 (host/laptop/home.nix から読む)。
  # systemd の sunshine.service は modules/system/common/sunshine/sunshine.nix の設定ファイルを使うので、
  # これは sunshine を手で起動した時用
  xdg.configFile."sunshine/sunshine.conf".text = ''
    capture = wlr
    output_name = HEADLESS-1
    controller = disabled
    keyboard = disabled
    locale = ja
    mouse = disabled
  '';
}
