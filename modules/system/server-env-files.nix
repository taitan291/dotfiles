# server の .env の置き場所。どちらも無くてよく、同じ項目があれば後ろのファイルが優先される。
# git 管理外なので flake からは読まず、systemd が起動時に読む。
[
  "/var/lib/cloudflared/.env" # 以前の置き場所
  "/home/taitan/.config/nixos/host/server/.env"
]
