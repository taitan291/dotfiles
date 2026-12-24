{
  config,
  lib,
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

  warnings =
    lib.optional (config.users.users.taitan.openssh.authorizedKeys.keys == [])
    "taitan の SSH 公開鍵が設定に登録されていないため、SSH でログインできない可能性があります。host/${config.networking.hostName}/configuration.nix の authorizedKeys.keys に追加してください。";
}
