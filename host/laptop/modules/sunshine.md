# sunshineの使用の方法

普段は sunshine は止まっていて、ファイアウォールも閉じている。

## ON / OFF
- `Super+G` か `sunshine-toggle` で切り替え (`sunshine-toggle on|off|status` も可)
- ON にすると
  1. 仮想ディスプレイ `HEADLESS-1` (1770x1230@60) を作る
  2. サブ画面用のワークスペース(11~20, 22)を `HEADLESS-1` へ移す
     (ON の間は `Super+Ctrl+数字` / `Super+Ctrl+D` で開くワークスペースも `HEADLESS-1` に出る)
  3. Moonlight 用ポート (TCP 47984 47989 48010 / UDP 47998 47999 48000 48002 48010) を開ける
  4. `systemctl --user start sunshine.service`
- OFF で逆順に戻す (ワークスペースは HDMI-A-1、繋がっていなければ eDP-1 へ)

## 初回のペアリング
1. ON にした状態で laptop 上で `https://localhost:47990/` を開き "username" と "passwd" でログイン
   (Web UI のポートは外に開けていない)
2. ipad で Moonlight を立ち上げ pin で接続する

## 確認
- `systemctl --user status sunshine.service`
- `systemctl status sunshine-firewall.service` (ポートを開けている間 active)
- `sudo nixos-firewall-tool show`
