{...}: {
  networking.networkmanager = {
    enable = true;
    # 有線の設定。インターネットへは DHCP で出たまま、LAN 用の固定 IP を 1 つ追加する。
    # DHCP の範囲は上流 (テザリングなど) で変わりうるので、そちらの IP は固定しない。
    ensureProfiles.profiles.lan = {
      connection = {
        id = "lan";
        type = "ethernet";
        autoconnect-priority = 10;
      };
      ipv4 = {
        method = "auto";
        address1 = "10.77.0.1/24";
        dhcp-timeout = 2147483647; # DHCP が無くても接続を切らず、固定 IP を残す
      };
      ipv6.method = "auto";
    };
  };
}
