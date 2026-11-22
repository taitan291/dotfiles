# Claude Desktop (公式 Linux ビルド) を pkgs に生やす overlay。
# Anthropic 公式 apt リポジトリの .deb を展開し、同梱 Electron を FHS 環境で動かす。
# 更新手順:
#   curl -sSL https://downloads.claude.ai/claude-desktop/apt/stable/dists/stable/main/binary-amd64/Packages \
#     | grep -E '^(Version|SHA256):' | paste - - | sort -V -k2 | tail -1
#   で得た Version / SHA256 を下の version / hash に反映する。
final: prev: let
  version = "6.28899.2";
  hash = "sha256-t8vMR6jDfP5AnrFGiFsBlv/Nmx8pvhZC63iolNie9rE=";
in {
  claude-desktop-unwrapped = final.stdenvNoCC.mkDerivation {
    pname = "claude-desktop-unwrapped";
    inherit version;

    src = final.fetchurl {
      url = "https://downloads.claude.ai/claude-desktop/apt/stable/pool/main/c/claude-desktop/claude-desktop_${version}_amd64.deb";
      inherit hash;
    };

    nativeBuildInputs = [final.dpkg];

    unpackPhase = ''
      runHook preUnpack
      # chrome-sandbox の setuid ビットは sandbox 内で設定できないので落として展開
      dpkg-deb --fsys-tarfile $src | tar -x --no-same-permissions --no-same-owner
      runHook postUnpack
    '';

    dontBuild = true;
    dontStrip = true;
    dontPatchELF = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out
      cp -r usr/lib usr/share $out/
      rm -rf $out/share/lintian $out/share/doc
      runHook postInstall
    '';

    meta = {
      description = "Desktop application for Claude.ai";
      homepage = "https://claude.ai";
      license = final.lib.licenses.unfree;
      platforms = ["x86_64-linux"];
      sourceProvenance = [final.lib.sourceTypes.binaryNativeCode];
      mainProgram = "claude-desktop";
    };
  };

  # Electron の実行時依存に加え、MCP サーバー (npx / uvx / docker) を動かすため FHS 環境で包む
  claude-desktop = final.buildFHSEnv {
    name = "claude-desktop";
    inherit version;
    targetPkgs = pkgs:
      with pkgs; [
        # Electron runtime
        alsa-lib
        at-spi2-atk
        at-spi2-core
        cairo
        cups
        dbus
        expat
        glib
        gtk3
        libdrm
        libgbm
        libglvnd
        libnotify
        libpulseaudio
        libsecret
        libuuid
        libxkbcommon
        mesa
        nspr
        nss
        pango
        pipewire
        systemd
        libayatana-appindicator
        xdg-utils
        libx11
        libxcomposite
        libxdamage
        libxext
        libxfixes
        libxrandr
        libxtst
        libxcb
        libxshmfence
        # Claude Code / Cowork 用ツール
        bubblewrap
        openssh
        socat
        # MCP サーバー
        docker
        glibc
        openssl
        nodejs
        uv
      ];
    runScript = "${final.claude-desktop-unwrapped}/lib/claude-desktop/claude-desktop";
    extraInstallCommands = ''
      mkdir -p $out/share/applications
      cp ${final.claude-desktop-unwrapped}/share/applications/com.anthropic.Claude.desktop $out/share/applications/

      mkdir -p $out/share/icons $out/share/pixmaps
      cp -r ${final.claude-desktop-unwrapped}/share/icons/* $out/share/icons/
      cp ${final.claude-desktop-unwrapped}/share/pixmaps/* $out/share/pixmaps/
    '';
    meta = final.claude-desktop-unwrapped.meta;
  };
}
