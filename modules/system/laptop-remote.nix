{pkgs, ...}: {
  # サーバー (host/server) へ接続するためのもの。
  # programs.mosh は待ち受け用に UDP ポートを開くので使わず、コマンドだけ入れる。
  environment.systemPackages = [pkgs.mosh];

  # 初回だけ `sudo tailscale up` を実行してログインする
  services.tailscale.enable = true;
}
