{inputs, ...}: {
  imports = [inputs.voice-server.nixosModules.default];

  services.voice-server = {
    enable = true;
    credentialsDir = "/var/lib/secrets/voice-server";
    settings = {
      # voisona_url = "http://win-voice:32766";
      voisona_url = "http://taitan-notepc:32766";
      profiles."ui-normal-1" = {
        voice_name = "ui_ja_JP";
        voice_version = "2.0.0";
      };
    };
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [8090];
}
