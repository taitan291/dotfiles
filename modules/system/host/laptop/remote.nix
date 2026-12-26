{pkgs, ...}: {
  environment.systemPackages = [pkgs.mosh];

  services.tailscale.enable = true;

  networking.networkmanager.ensureProfiles.profiles.wired.ipv4 = {
    address1 = "10.77.0.2/24";
    dhcp-timeout = 2147483647;
  };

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
    settings.builders-use-substitutes = true;
  };

  programs.ssh = {
    # root (nix-daemon) は taitan の known_hosts を見ないので、ここで登録する
    knownHosts.server.publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOoxgHEwUVTbWrbD38W4J0cOQyqvGsHgpRDM0ZhVZwDm";
    extraConfig = ''
      Host server
        ConnectTimeout 5
        ServerAliveInterval 15
    '';
  };
}
