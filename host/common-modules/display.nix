{
  pkgs,
  inputs,
  ...
}: let
  hyprlandPkgs = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system};
in {
  # ログイン画面(greetd + cage + quickshell)は uindows 側のモジュール
  imports = ["${inputs.uindows-themes}/greetd-uindows/module.nix"];

  services.xserver = {
    enable = true;
    displayManager.lightdm.enable = false;
    xkb = {
      layout = "jp";
      variant = "106";
      options = "ctrl:nocaps";
    };
  };

  services.libinput.enable = true;

  # ログイン画面。greetd が同じ VT でそのまま Hyprland を起動し、
  # cage は終了時に最後の画面(カード)を残すので、ログイン時に黒が挟まらない。
  # キーボード配列は上の xkb 設定が cage に渡される。
  services.uindows-greeter = {
    enable = true;
    user = "taitan";
  };

  # 以前の SDDM 版。戻すときは上の enable を false、下の enable を true にする
  services.displayManager.sddm = {
    enable = false;
    # ログイン画面を X ではなく Wayland(weston) で動かす。
    # X サーバーの終了と画面の受け渡しがなくなり、Hyprland へ切り替わる時の黒を減らせる。
    # キーボード配列は上の xkb 設定がそのまま weston に渡される。
    # weston で動かない場合(NVIDIA など)は wayland.compositor = "kwin"; を試す
    wayland.enable = true;
    theme = "sddm-uindows-theme";
    package = pkgs.kdePackages.sddm;
  };

  # SDDM から Hyprland へ VT が切り替わる一瞬、テキストコンソールが見える。
  # その背景(パレット0番)をカードと同じピンクにし、カーソルも消す。
  # 副作用: Ctrl+Alt+F2 などの TTY もピンク背景・暗い文字になる
  console.colors = [
    "fe9da6" # 0 背景
    "b3202d"
    "2f7d32"
    "8a6d00"
    "2b4c9a"
    "8e2d78"
    "1f6f78"
    "3b2a2c" # 7 通常の文字色
    "c9737c"
    "d32f3f"
    "3c9a40"
    "a88600"
    "3d63c0"
    "b03a96"
    "2a8a95"
    "1f1416"
  ];
  boot.kernelParams = ["vt.global_cursor_default=0"];
  environment.systemPackages = with pkgs; [
    sddm-uindows-theme
  ];

  # hyprland.cachix.org のバイナリキャッシュを使うため flake の package を使う
  # (inputs.hyprland には nixpkgs を follows させないこと。ハッシュが変わりキャッシュに当たらなくなる)
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    package = hyprlandPkgs.hyprland;
    portalPackage = hyprlandPkgs.xdg-desktop-portal-hyprland;
  };
}
