{
  inputs,
  pkgs,
  ...
}: let
  tap = "vm-claude";
  net = import ./claude-net.nix;
in {
  # Claude Code を動かす隔離 VM。準備の手順は README の「Claude 用の VM」を参照。
  # サーバーのファイルは共有しないので、.env や SSH 鍵は VM から見えない。
  imports = [inputs.microvm.nixosModules.host];

  microvm.vms.claude = {
    specialArgs = {inherit net;};
    config = ./claude-guest.nix;
  };
  hardware.ksm.enable = false; # VM が 1 台だけなので、メモリの共有は不要

  systemd.services = {
    # SSH の公開鍵 (ssh.nix が .env から作る) を VM に渡すので、先に作っておく
    "microvm@claude" = {
      wants = ["ssh-env-keys.service"];
      after = ["ssh-env-keys.service"];
      serviceConfig = {
        ProtectHome = true; # QEMU からも /home (.env のある場所) を見えなくする
        # VM の中で追加した Nix ストアは、起動のたびに作り直す
        # (残すと、VM の更新後に Nix のデータベースと中身がずれる)
        ExecStartPre = "${pkgs.coreutils}/bin/rm -f nix-store.img";
      };
    };
  };

  networking = {
    hosts.${net.guest} = ["claude-vm"];

    networkmanager.unmanaged = ["interface-name:${tap}"];
    interfaces.${tap}.ipv4.addresses = [
      {
        address = net.host;
        prefixLength = net.prefixLength;
      }
    ];
    nat = {
      enable = true;
      internalIPs = ["${net.guest}/32"];
    };

    # VM から行けるのはインターネットだけにする。サーバー自身、LAN、Tailscale の先には行けない。
    # Tailscale は自分の許可ルールを filter の先頭に入れるので、それより前に通る mangle で止める。
    # サーバーから VM への接続 (SSH) の返事だけは通す。
    firewall = {
      extraCommands = ''
        ip46tables -w -t mangle -N claude-vm 2>/dev/null || ip46tables -w -t mangle -F claude-vm
        iptables -w -t mangle -A claude-vm -m conntrack --ctstate ESTABLISHED -j RETURN
        iptables -w -t mangle -A claude-vm ! -s ${net.guest} -j DROP
        iptables -w -t mangle -A claude-vm -m addrtype ! --dst-type UNICAST -j DROP
        for range in 0.0.0.0/8 10.0.0.0/8 100.64.0.0/10 127.0.0.0/8 169.254.0.0/16 172.16.0.0/12 192.168.0.0/16; do
          iptables -w -t mangle -A claude-vm -d "$range" -j DROP
        done
        ip6tables -w -t mangle -A claude-vm -j DROP
        ip46tables -w -t mangle -D PREROUTING -i ${tap} -j claude-vm 2>/dev/null || true
        ip46tables -w -t mangle -I PREROUTING -i ${tap} -j claude-vm
      '';
      extraStopCommands = ''
        ip46tables -w -t mangle -D PREROUTING -i ${tap} -j claude-vm 2>/dev/null || true
        ip46tables -w -t mangle -F claude-vm 2>/dev/null || true
        ip46tables -w -t mangle -X claude-vm 2>/dev/null || true
      '';
    };
  };
}
