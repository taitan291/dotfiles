{pkgs, ...}: {
  # サーバー (host/server) へ接続するためのもの。
  # programs.mosh は待ち受け用に UDP ポートを開くので使わず、コマンドだけ入れる。
  environment.systemPackages = [pkgs.mosh];

  # 初回だけ `sudo tailscale up` を実行してログインする
  services.tailscale.enable = true;

  # サーバー (10.77.0.1) と同じ範囲の固定 IP を、有線の設定 (networking.nix の wired) に追加する。
  # 普段の IP は DHCP のまま
  networking.networkmanager.ensureProfiles.profiles.wired.ipv4 = {
    address1 = "10.77.0.2/24";
    dhcp-timeout = 2147483647; # DHCP が無くても接続を切らず、固定 IP を残す
  };

  # ビルドをサーバーに任せる。server は Tailscale の名前で、有線でつながっていれば LAN 内を直接通る。
  # サーバーに届かないときや空きがないときは、そのまま laptop でビルドする
  nix = {
    distributedBuilds = true;
    buildMachines = [
      {
        hostName = "server";
        protocol = "ssh-ng";
        sshUser = "taitan";
        sshKey = "/home/taitan/.ssh/id_ed25519"; # root が使うので、パスフレーズなしの鍵が必要
        systems = ["x86_64-linux"];
        maxJobs = 4; # 同時に任せるビルドの数
        supportedFeatures = ["big-parallel"];
      }
    ];
    # 依存パッケージは laptop から送らず、サーバーがキャッシュから直接取得する
    settings.builders-use-substitutes = true;
  };

  # サーバーが止まっているときに待たされないようにする
  programs.ssh.extraConfig = ''
    Host server
      ConnectTimeout 5
      ServerAliveInterval 15
  '';
}
