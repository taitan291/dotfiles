{
  config,
  lib,
  pkgs,
  ...
}: {
  services.openssh = {
    enable = true;
    # 公開鍵認証のみ許可する
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # 回線が切れても続けられる SSH。UDP 60000-61000 も開く (接続元にも mosh が必要)
  programs.mosh.enable = true;

  # 手元の Ghostty (TERM=xterm-ghostty) から接続したとき、nvim などの色を正しく表示する
  environment.systemPackages = [pkgs.ghostty.terminfo];

  warnings =
    lib.optional (config.users.users.taitan.openssh.authorizedKeys.keys == [])
    "taitan の SSH 公開鍵が設定に登録されていないため、SSH でログインできない可能性があります。host/${config.networking.hostName}/configuration.nix の authorizedKeys.keys に追加してください。";
}
