{lib, ...}: let
  home = ../../modules/home;
in {
  imports = [
    (home + "/common.nix")
    (home + "/nvim")
  ];

  # GUI が無いので、common.nix が読み込むデスクトップ向けの設定を無効にする
  xdg.portal.enable = lib.mkForce false;
  xdg.mimeApps.enable = lib.mkForce false;

  # 空にすると SSH 越しでは OSC 52 が使われ、"+y で手元のクリップボードへコピーできる
  programs.nixvim.opts.clipboard = lib.mkForce "";
}
