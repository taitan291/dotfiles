# Claude 用の VM の中身 (サーバー側の設定は claude.nix)
{
  lib,
  net,
  pkgs,
  ...
}: let
  home = "/home/claude";
  dotfiles = "${home}/dotfiles";
  rwStore = "/nix/.rw-store";
  mac = "02:00:00:00:00:01";
in {
  microvm = {
    hypervisor = "qemu";
    qemu.machine = "q35"; # 既定の軽量な "microvm" より起動は少し遅いが、標準的な PC と同じ構成
    vcpu = 2;
    mem = 4096; # MB

    interfaces = [
      {
        type = "tap";
        id = "vm-claude";
        inherit mac;
      }
    ];

    # サーバーの /var/lib/microvms/claude に置くディスク。使った分だけ容量を取る。
    volumes = [
      {
        # Claude のログイン情報と作業中のファイル。VM を更新しても残る
        image = "home.img";
        mountPoint = "/home";
        size = 20 * 1024; # MB
      }
      {
        # VM の中で nix build などをしたときの置き場所。起動のたびに空になる
        image = "nix-store.img";
        mountPoint = rwStore;
        size = 30 * 1024; # MB
      }
    ];
    writableStoreOverlay = rwStore;

    # サーバーに登録した SSH の公開鍵で、VM にも入れるようにする
    credentialFiles."ssh.authorized_keys.root" = "/run/ssh-env-keys/taitan";
  };
  fileSystems."/home".neededForBoot = true;

  systemd.tmpfiles.rules = [
    "f^ /run/ssh-keys/claude 0444 root root - ssh.authorized_keys.root"
    "d ${rwStore}/build 0755 root root -"
  ];

  networking = {
    useDHCP = false;
    nameservers = ["1.1.1.1" "8.8.8.8"];
  };
  systemd.network.networks."10-lan" = {
    matchConfig.MACAddress = mac;
    address = ["${net.guest}/${toString net.prefixLength}"];
    gateway = [net.host];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
    authorizedKeysFiles = ["/run/ssh-keys/%u"];
    # / は起動のたびに消えるので、ホスト鍵は /home のディスクに残す
    hostKeys = [
      {
        type = "ed25519";
        path = "/home/.ssh-host/ed25519_key";
      }
    ];
  };

  # sudo は使えない普通のユーザー
  users.users.claude = {
    isNormalUser = true;
    inherit home;
    extraGroups = ["systemd-journal"]; # サービスのログを読めるようにする
  };

  environment.systemPackages = [pkgs.git pkgs.claude-code];
  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    build-dir = "${rwStore}/build"; # / はメモリ上にあるので、ビルドはディスクで行う
  };

  systemd.services.clone-dotfiles = {
    description = "Clone dotfiles";
    wantedBy = ["multi-user.target"];
    wants = ["network-online.target"];
    after = ["network-online.target"];
    unitConfig = {
      ConditionPathExists = "!${dotfiles}";
      StartLimitIntervalSec = 0;
    };
    serviceConfig = {
      Type = "oneshot";
      User = "claude";
      ExecStart = "${lib.getExe pkgs.git} clone https://github.com/taitan291/dotfiles.git ${dotfiles}";
      Restart = "on-failure";
      RestartSec = 30;
    };
  };

  # Remote Control。ログインするまでは起動しない。
  # 10 分ほどネットワークが切れると終了するので、いつも起動し直す。
  systemd.paths.claude-remote-control = {
    wantedBy = ["multi-user.target"];
    pathConfig.PathExists = "${home}/.claude/.credentials.json";
  };
  systemd.services.claude-remote-control = {
    description = "Claude Code Remote Control";
    after = ["clone-dotfiles.service"];
    unitConfig.StartLimitIntervalSec = 0;
    serviceConfig = {
      User = "claude";
      WorkingDirectory = dotfiles;
      ExecStart = "${lib.getExe pkgs.bashInteractive} -lc 'exec claude remote-control --name claude-vm'";
      Restart = "always";
      RestartSec = 30;
    };
  };

  time.timeZone = "Asia/Tokyo";
  system.stateVersion = "26.11";
}
