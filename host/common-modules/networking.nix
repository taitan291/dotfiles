{...}: {
  networking.networkmanager = {
    enable = true;
    ensureProfiles.profiles = {
      wired = {
        connection = {
          id = "wired";
          type = "ethernet";
          interface-name = "enp0s31f6";
        };
        ipv4 = {
          method = "auto";
          route-metric = 50;
        };
      };
    };
  };
}
