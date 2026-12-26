{
  config,
  lib,
  pkgs,
  host,
  ...
}: let
  # Sunshine は普段は止めておき、sunshine-toggle (Super+G) で使う時だけ
  #   仮想ディスプレイ HEADLESS-1 作成 → サブ用WS(11~20, 22)をそこへ → ポートを開ける → sunshine 起動
  # を行う (mac は仮想ディスプレイを作らず eDP-1 を配信する)。OFF で全部元に戻す。
  # 使い方は README.md の「Sunshine (laptop)」
  headless = "HEADLESS-1";
  useHeadless = host != "mac";
  # 配信する出力
  output =
    if useHeadless
    then headless
    else "eDP-1";

  # Moonlight の接続に使うポート (ベース 47989 からのオフセット)。
  # Web UI (47990) は開けない: ペアリングや設定は laptop 上の https://localhost:47990 で行う
  basePort = config.services.sunshine.settings.port;
  ports =
    map (o: {
      proto = "tcp";
      port = basePort + o;
    }) [(-5) 0 21]
    ++ map (o: {
      proto = "udp";
      port = basePort + o;
    }) [9 10 11 13 21];
  fwCmds = action:
    lib.concatMapStringsSep "\n" (p:
      "nixos-firewall-tool ${action} ${p.proto} ${toString p.port}"
      + lib.optionalString (action == "close") " || true")
    ports;
  # 開け直す (二重に追加しないよう先に閉じる)
  fwReopen = ''
    ${fwCmds "close"}
    ${fwCmds "open"}
  '';
  # nixos-firewall-tool の open は、ファイアウォールの再起動/リロードで消える。
  # その時はこのユニットも追従して開け直す
  fwUnit =
    if config.networking.nftables.enable
    then "nftables.service"
    else "firewall.service";

  sunshine-toggle = pkgs.writeShellApplication {
    name = "sunshine-toggle";
    runtimeInputs = with pkgs; [jq libnotify coreutils];
    text = ''
      HEADLESS="${headless}"
      OUTPUT="${output}"
      # mac は仮想ディスプレイを作らず、実際の出力 ($OUTPUT) をそのまま配信する
      USE_HEADLESS="${
        if useHeadless
        then "1"
        else "0"
      }"

      notify() { notify-send -a Sunshine "Sunshine" "$1" || true; }

      has_headless() {
        hyprctl -j monitors all | jq -e --arg n "$HEADLESS" 'any(.[]; .name == $n)' >/dev/null
      }

      is_on() {
        if [ "$USE_HEADLESS" = 1 ]; then
          systemctl --user is-active --quiet sunshine.service || has_headless
        else
          systemctl --user is-active --quiet sunshine.service
        fi
      }

      # binds.lua で定義している UindowsSunshineSub を呼ぶ (サブ用WSの割り当て変更と移動)
      hypr_sub() {
        if [ "$USE_HEADLESS" != 1 ]; then return; fi
        local out
        out=$(hyprctl eval "UindowsSunshineSub($1)" 2>&1) || true
        case "$out" in
        "" | ok) ;;
        *) echo "hyprctl eval: $out" >&2 ;;
        esac
      }

      ensure_headless() {
        if has_headless; then return 0; fi
        hyprctl output create headless "$HEADLESS" >/dev/null
        for _ in $(seq 1 50); do
          if has_headless; then return 0; fi
          sleep 0.1
        done
        has_headless
      }

      turn_off() {
        systemctl --user stop sunshine.service || true
        systemctl --no-ask-password stop sunshine-firewall.service || true
        if [ "$USE_HEADLESS" = 1 ]; then
          # WSを HDMI-A-1 (無ければ main) へ戻してから仮想ディスプレイを消す
          hypr_sub false
          if has_headless; then
            hyprctl output remove "$HEADLESS" >/dev/null || true
          fi
        fi
        if [ "''${1:-}" != quiet ]; then notify "OFF"; fi
      }

      turn_on() {
        if [ "$USE_HEADLESS" = 1 ]; then
          # 先にサブ用WSの割り当てを HEADLESS-1 にしておくと、作成時に Hyprland が既存WSを移してくれる
          hypr_sub true
          if ! ensure_headless; then
            hypr_sub false
            notify "仮想ディスプレイ $HEADLESS を作れませんでした"
            exit 1
          fi
          # 作成時に移り切らなかったWSがあれば移す
          hypr_sub true
        fi

        if ! systemctl --no-ask-password start sunshine-firewall.service; then
          notify "ポートを開けられませんでした (sunshine-firewall.service)"
          turn_off quiet
          exit 1
        fi
        systemctl --user start sunshine.service
        notify "ON: $OUTPUT を配信中"
      }

      only_internal() {
        hyprctl -j monitors all | jq -e --arg h "$HEADLESS" \
          'all(.[]; (.name | startswith("eDP-")) or .name == $h or .name == "FALLBACK")' >/dev/null
      }

      case "''${1:-toggle}" in
      on) turn_on ;;
      auto)
        # 外部出力が無い時だけ配信を ON にする
        if only_internal && ! is_on; then
          turn_on
        fi
        ;;
      off) turn_off ;;
      toggle) if is_on; then turn_off; else turn_on; fi ;;
      status)
        if is_on; then echo on; else echo off; fi
        ;;
      *)
        echo "usage: sunshine-toggle [on|off|toggle|status|auto]" >&2
        exit 1
        ;;
      esac
    '';
  };
in {
  services.sunshine = {
    enable = true;
    # 自動起動しない・ポートも常時は開けない (sunshine-toggle が必要な時だけ開ける)
    autoStart = false;
    capSysAdmin = true;
    openFirewall = false;
    settings = {
      capture = "wlr";
      # laptop: sunshine-toggle が作る仮想ディスプレイ / mac: eDP-1 をそのまま配信する
      output_name = output;
    };
    applications.apps = [
      {
        name = "Desktop";
        image-path = "desktop.png";
        auto-detach = true;
        wait-all = true;
        exit-timeout = 5;
      }
    ];
  };

  environment.systemPackages = [sunshine-toggle];

  # Sunshine 用ポートを開けている間だけ active になる root のユニット
  systemd.services.sunshine-firewall = {
    description = "Open Sunshine ports while sunshine-toggle is on";
    after = [fwUnit];
    partOf = [fwUnit];
    unitConfig.ReloadPropagatedFrom = fwUnit;
    path = [pkgs.nixos-firewall-tool config.networking.firewall.package];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = fwReopen;
    reload = fwReopen;
    preStop = fwCmds "close";
  };

  # taitan が sunshine-firewall.service を start/stop する時だけパスワードなしで許可する
  security.polkit.enable = true;
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units" &&
          action.lookup("unit") == "sunshine-firewall.service" &&
          subject.user == "taitan") {
        var verb = action.lookup("verb");
        if (verb == "start" || verb == "stop" || verb == "restart") {
          return polkit.Result.YES;
        }
      }
    });
  '';

  boot.kernelModules = ["thunderbolt-net"];
  services.hardware.bolt.enable = true;

  # networking = {
  #   # networkmanager.unmanaged = ["enp0s31f6"];
  #   # interfaces = {
  #   #   enp0s31f6 = {
  #   #     useDHCP = false;
  #   #     ipv4.addresses = [
  #   #       {
  #   #         address = "192.168.50.1";
  #   #         prefixLength = 24;
  #   #       }
  #   #     ];
  #   #   };
  #   #   thunderbolt0 = {
  #   #     useDHCP = false;
  #   #     ipv4.addresses = [
  #   #       {
  #   #         address = "192.168.50.1";
  #   #         prefixLength = 24;
  #   #       }
  #   #     ];
  #   #   };
  #   # };
  #   firewall.interfaces = {
  #     enp0s31f6 = {
  #       allowedTCPPorts = [47984 47989 48010];
  #       allowedUDPPorts = [47998 47999 48000 48002];
  #     };
  #     thunderbolt0 = {
  #       allowedTCPPorts = [47984 47989 48010];
  #       allowedUDPPorts = [47998 47999 48000 48002];
  #     };
  #   };
  # };
}
