{
  lib,
  pkgs,
  ...
}: let
  # 実際の値と認証ファイルはリポジトリに入れず、サーバーのここに置く
  dir = "/var/lib/cloudflared";
in {
  # Web 公開用の Cloudflare Tunnel。準備の手順は README の「Web 公開」を参照。
  # flake は git 管理外の .env を評価時に読めないので、services.cloudflared (ID を評価時に使う) ではなく
  # 起動時に .env を読んで設定を作る。
  environment.systemPackages = [pkgs.cloudflared];

  systemd.tmpfiles.rules = ["d ${dir} 0700 root root -"];

  systemd.services.cloudflared-tunnel = {
    description = "Cloudflare Tunnel";
    wantedBy = ["multi-user.target"];
    wants = ["network-online.target"];
    after = ["network-online.target"];

    # 準備ができるまでは、失敗にせず起動を見送る
    unitConfig.ConditionPathExists = [
      "${dir}/.env"
      "${dir}/credentials.json"
    ];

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
      EnvironmentFile = "${dir}/.env";
      LoadCredential = "credentials.json:${dir}/credentials.json";
      DynamicUser = true;
      RuntimeDirectory = "cloudflared-tunnel";
      RuntimeDirectoryMode = "0700";
      Restart = "on-failure";
      RestartSec = 10;
    };
  };
}
