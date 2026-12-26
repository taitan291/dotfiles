{
  lib,
  pkgs,
  ...
}: let
  envFiles = import ./server-env-files.nix;
  # 認証ファイルは秘密情報なので、リポジトリの外に置く
  credentials = "/var/lib/cloudflared/credentials.json";
in {
  # Web 公開用の Cloudflare Tunnel。準備の手順は README の「Web 公開」を参照。
  # flake は git 管理外の .env を評価時に読めないので、services.cloudflared (ID を評価時に使う) ではなく
  # 起動時に .env を読んで設定を作る。
  environment.systemPackages = [pkgs.cloudflared];

  systemd.tmpfiles.rules = ["d ${dirOf credentials} 0700 root root -"];

  systemd.services.cloudflared-tunnel = {
    description = "Cloudflare Tunnel";
    wantedBy = ["multi-user.target"];
    wants = ["network-online.target"];
    after = ["network-online.target"];

    # 準備ができるまでは、失敗にせず起動を見送る
    # ("|" 付きは、どれか 1 つがあればよい)
    unitConfig.ConditionPathExists = [credentials] ++ map (file: "|${file}") envFiles;

    script = ''
      : "''${CLOUDFLARE_TUNNEL_ID:?.env に書いてください}"
      : "''${CLOUDFLARE_TUNNEL_DOMAIN:?.env に書いてください}"
      : "''${CLOUDFLARE_TUNNEL_SERVICE:?.env に書いてください}"

      cat > "$RUNTIME_DIRECTORY/config.yml" <<EOF
      tunnel: "$CLOUDFLARE_TUNNEL_ID"
      credentials-file: "$CREDENTIALS_DIRECTORY/credentials.json"
      ingress:
        - hostname: "$CLOUDFLARE_TUNNEL_DOMAIN"
          service: "$CLOUDFLARE_TUNNEL_SERVICE"
        - service: http_status:404
      EOF

      exec ${lib.getExe pkgs.cloudflared} --no-autoupdate --config "$RUNTIME_DIRECTORY/config.yml" tunnel run
    '';

    serviceConfig = {
      EnvironmentFile = map (file: "-${file}") envFiles;
      LoadCredential = "credentials.json:${credentials}";
      DynamicUser = true;
      RuntimeDirectory = "cloudflared-tunnel";
      RuntimeDirectoryMode = "0700";
      Restart = "on-failure";
      RestartSec = 10;
    };
  };

  # .env か認証ファイルを置く、または書き換えると、トンネルを起動し直す
  systemd.paths.cloudflared-tunnel-reload = {
    wantedBy = ["multi-user.target"];
    pathConfig.PathChanged = envFiles ++ [credentials];
  };
  systemd.services.cloudflared-tunnel-reload = {
    description = "Restart Cloudflare Tunnel when .env changes";
    serviceConfig.Type = "oneshot";
    script = "systemctl restart cloudflared-tunnel.service";
  };
}
