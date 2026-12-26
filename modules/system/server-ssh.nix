{
  lib,
  pkgs,
  ...
}: let
  envFiles = import ./server-env-files.nix;
in {
  services.openssh = {
    enable = true;
    # 公開鍵認証のみ許可する
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
    # 下の ssh-env-keys が .env から作るファイル (~/.ssh/authorized_keys もそのまま使える)
    authorizedKeysFiles = ["/run/ssh-env-keys/%u"];
  };

  # sshd は .env を直接読めないので、SSH_AUTHORIZED_KEY で始まる変数を鍵ファイルに書き出す。
  # 起動時と、.env を書き換えたときに動く。
  systemd.services.ssh-env-keys = {
    description = "Write SSH authorized keys from .env";
    wantedBy = ["multi-user.target"];
    script = ''
      umask 022
      for name in ''${!SSH_AUTHORIZED_KEY@}; do
        printf '%s\n' "''${!name}"
      done > /run/ssh-env-keys/taitan.new
      mv /run/ssh-env-keys/taitan.new /run/ssh-env-keys/taitan

      # 読み込んだ鍵をログに残す (journalctl -u ssh-env-keys)
      ${lib.getExe' pkgs.openssh "ssh-keygen"} -lf /run/ssh-env-keys/taitan \
        || echo "有効な SSH 公開鍵が .env にありません"
    '';
    serviceConfig = {
      Type = "oneshot";
      EnvironmentFile = map (file: "-${file}") envFiles;
      User = "taitan"; # .env は taitan が書き換えられるので、root では動かさない
      RuntimeDirectory = "ssh-env-keys";
      RuntimeDirectoryPreserve = true;
    };
  };
  systemd.paths.ssh-env-keys = {
    wantedBy = ["multi-user.target"];
    pathConfig.PathChanged = envFiles;
  };

  # 回線が切れても続けられる SSH。UDP 60000-61000 も開く (接続元にも mosh が必要)
  programs.mosh.enable = true;

  # 手元の Ghostty (TERM=xterm-ghostty) から接続したとき、nvim などの色を正しく表示する
  environment.systemPackages = [pkgs.ghostty.terminfo];
}
