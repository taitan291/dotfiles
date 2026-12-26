{...}: {
  # 初回だけサーバーで `sudo tailscale up` を実行してログインする
  services.tailscale = {
    enable = true;
    openFirewall = true; # 中継を通さず直接つなげるように UDP 41641 を開く
  };
}
