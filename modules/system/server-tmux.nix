{...}: {
  programs.tmux = {
    enable = true;
    terminal = "tmux-256color";
    escapeTime = 10; # nvim で Esc の反応が遅れないようにする
    # 既定の /run/user/<uid> はログアウトで消え、切断後に再接続できなくなるため /tmp に置く
    secureSocket = false;
    extraConfig = ''
      # nvim のカラースキームを 24bit カラーのまま手元の端末へ渡す
      set -as terminal-features ",xterm*:RGB:clipboard"
      # tmux 内でコピーした内容を手元のクリップボードにも送る (OSC 52)
      set -g set-clipboard on
      # mosh は宛先 "c" 付きの OSC 52 しか通さないので明示する
      set -as terminal-overrides ",xterm*:Ms=\\E]52;c%p1%s;%p2%s\\7"
      set -g focus-events on
    '';
  };
}
