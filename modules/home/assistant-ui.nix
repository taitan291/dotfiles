{inputs, ...}: {
  imports = [inputs.assistant-ui.homeManagerModules.default];

  services.assistant-ui = {
    enable = true;
    # autoStart = true;
  };
  services.assistant-ui.voiceServer = {
    url = "http://server:8090";
    profile = "ui-normal-1";
  };
}
