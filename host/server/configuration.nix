{...}: let
  system = ../../modules/system;
in {
  networking.hostName = "server";
  networking.networkmanager.enable = true;
  i18n.defaultLocale = "ja_JP.UTF-8";

  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
    efi.canTouchEfiVariables = true;
  };

  # system/overlays.nix は非公開リポジトリ (SSH 鍵が必要) を参照するので使わず、
  # nvim に必要なオーバーレイだけを読み込む
  nixpkgs.overlays = [
    (import ../../modules/home/nvim/overlays.nix)
  ];

  imports = [
    ./hardware-configuration.nix

    (system + "/server-ssh.nix")
    (system + "/server-tmux.nix")
    (system + "/server-tailscale.nix")
    (system + "/server-cloudflared.nix")
    (system + "/users.nix")
    (system + "/environment.nix")
    (system + "/nix.nix")
    (system + "/system.nix")
  ];
}
