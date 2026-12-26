{inputs, ...}: {
  nixpkgs.overlays = [
    (import ../../home/nvim/overlays.nix)
    (import ../../home/brave.nix)
    (import ../../home/claude-desktop.nix)
    inputs.nur.overlays.default
    inputs.uindows-themes.overlays.default
    inputs.rskk.overlays.default
    # inputs.assistant-ui.overlays.default
    inputs.nvim-habit.overlays.default
  ];
}
