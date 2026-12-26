{...}: let
  system = ../../modules/system;
in {
  networking.hostName = "server";
  i18n.defaultLocale = "ja_JP.UTF-8";

  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
    efi.canTouchEfiVariables = true;
  };

  # system/common/overlays.nix は非公開リポジトリ (SSH 鍵が必要) を参照するので使わず、
  # nvim に必要なオーバーレイだけを読み込む
  nixpkgs.overlays = [
    (import ../../modules/home/nvim/overlays.nix)
  ];

  imports = [
    ./hardware-configuration.nix

    (system + "/host/server/network.nix")
    (system + "/host/server/ssh.nix")
    (system + "/host/server/tmux.nix")
    (system + "/host/server/tailscale.nix")
    (system + "/host/server/cloudflared.nix")
    (system + "/host/server/vm/windows_vm.nix")
    (system + "/host/server/vms/claude.nix")
    (system + "/common/users.nix")
    (system + "/common/environment.nix")
    (system + "/common/nix.nix")
    (system + "/common/system.nix")

    (system + "/host/server/voice-server.nix")
  ];
}
