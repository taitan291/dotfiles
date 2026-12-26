# nixos

個人用の NixOS 設定。Flakes (flake-parts) + Home Manager で、3 台のホストを 1 つのリポジトリで管理している。

## ホスト

| ホスト | 用途 | ホスト固有の設定 |
| --- | --- | --- |
| `laptop` | ノート PC (Intel Xe) | Steam, Sunshine (Moonlight 配信), libfprint のオーバーレイ |
| `desktop` | デスクトップ | NVIDIA ドライバ, Steam |
| `wsl` | WSL (NixOS-WSL) | CLI 環境のみ (デスクトップ環境なし) |
| `server` | サーバー | SSH (公開鍵認証のみ), mosh, tmux, Tailscale, cloudflared, CLI 環境と Neovim (デスクトップ環境なし) |

## 構成

```
flake.nix                  # エントリポイント (flake-parts)
host/
  <host>/
    configuration.nix      # NixOS 設定 (modules/nixos とホスト専用モジュールを import)
    home.nix               # Home Manager 設定
    hardware-configuration.nix
modules/
  nixos/                   # NixOS モジュール
    default.nix            #   laptop / desktop 共通のモジュール一式
    desktop-*.nix          #   desktop 専用
    laptop-*.nix           #   laptop 専用
    laptop-sunshine/       #   laptop 専用: Sunshine の設定と差し替えモジュール
    steam.nix, wsl.nix     #   必要なホストだけが import する
  home/                    # Home Manager モジュール
    common.nix             #   全ホスト共通 (shell, git, yazi など。wsl はこれだけ)
    path.nix               #   デスクトップ環境向け一式 (laptop / desktop)
    hypr/ nvim/ emacs/ ... #   アプリごとの設定
```

ホスト専用のモジュールはファイル名に `desktop-` / `laptop-` を付けて区別している。

## 使用ソフト

| カテゴリ | ソフト |
| --- | --- |
| WM / デスクトップ | Hyprland (hyprexpo, Hyprlock, Hyprshot), SwayOSD, dunst, wofi, wlogout, Bibata カーソル |
| テーマ / ログイン | UindowsOS テーマ (greetd + quickshell のログイン画面, 壁紙, quickshell) |
| ターミナル / シェル | Ghostty (Catppuccin Mocha), zsh, Starship, zoxide, eza, bat, fd, direnv, pay-respects |
| エディタ | Neovim (nixvim), Emacs (twist.nix, emacs-pgtk) |
| 日本語入力 | fcitx5 + SKK, skkeleton, rskk |
| ファイラ | Yazi, Thunar |
| Git 関連 | Git, Jujutsu, GitHub CLI |
| AI | Claude Code, Claude Desktop, assistant-ui |
| ブラウザ / 通信 | Brave, Discord |
| ゲーム / 配信 | Steam, Prism Launcher, Wine, Sunshine (laptop) |
| ユーティリティ | Bitwarden, fastfetch, btop, Mission Center, nwg-displays, TigerVNC |
| オーディオ | PipeWire (WirePlumber), pavucontrol, playerctl, qpwgraph, wiremix |
| フォント | M PLUS 1 Code, JetBrains Mono, Noto CJK |
| 開発ツール | treefmt-nix, git-hooks.nix |

Neovim の LSP: nixd, lua_ls, pyright, clangd, gopls, Astro, Svelte, Tailwind CSS, HTML/CSS/JSON, ESLint, typescript-tools

Neovim の設定は `homeModules.nvim` として flake から公開している。

## 使い方

```sh
# システムに適用 (<host> は laptop / desktop / wsl / server)
sudo nixos-rebuild switch --flake .#<host>

# 依存の更新
nix flake update

# フォーマット (alejandra, stylua, prettier, shfmt)
nix fmt

# pre-commit フック (treefmt) を有効にする
nix develop

# Emacs パッケージの lock ファイルを更新
nix run .#update   # archive.lock を最新にする
nix run .#lock     # lock ファイルを生成する
```

`uindows-themes` と `assistant-ui` は SSH で取得する非公開リポジトリなので、ビルドには GitHub への SSH 鍵が必要。

## サーバー (server)

UEFI + systemd-boot を前提にしている。非公開リポジトリは参照しないので、GitHub の SSH 鍵が無くてもビルドできる。

公開したくない値は git に入れず、サーバーの `~/.config/nixos/host/server/.env` で管理する (見本は `host/server/.env_example`)。
リポジトリを別の場所に置く場合は `modules/system/server-env-files.nix` のパスを変える。

SSH は公開鍵認証だけを許可し、鍵は `.env` の `SSH_AUTHORIZED_KEY` に書く。保存すると自動で反映される。
最初の 1 回は SSH で入れないので、サーバー本体で行う。

```sh
cd ~/.config/nixos/host/server
cp .env_example .env
nvim .env
journalctl -u ssh-env-keys -n 5    # 読み込んだ鍵を確認
```

有線の IP は DHCP に加えて `10.77.0.1` を固定で持つ (`modules/system/server-network.nix`)。
接続元にも `10.77.0.2/24` のような同じ範囲の IP が必要。

mosh でも接続できる (`mosh taitan@<サーバー>`)。接続元にも mosh が必要で、UDP 60000-61000 を使う。
tmux も入っていて、`mosh taitan@<サーバー> -- tmux new -A -s main` で前回の画面に戻れる。

外出先からは Tailscale でつなぐ。初回だけサーバーで `sudo tailscale up` を実行してログインする。接続元にも Tailscale が必要。

### Web 公開 (Cloudflare Tunnel)

ドメインとトンネル ID も同じ `.env` に書く。認証ファイルを置くまで、トンネルは起動しない。

```sh
cloudflared tunnel login
cloudflared tunnel create server   # トンネル ID が表示される
cloudflared tunnel route dns server <ドメイン>
sudo install -m 600 ~/.cloudflared/<トンネルID>.json /var/lib/cloudflared/credentials.json
nvim ~/.config/nixos/host/server/.env  # ID・ドメイン・公開するアプリの場所を書き換える
systemctl status cloudflared-tunnel
```

## Sunshine (laptop)

laptop を Moonlight 用のサブ画面として配信する。普段は Sunshine を止めていて、ファイアウォールも閉じている。

### ON / OFF

- `Super+G` か `sunshine-toggle` で切り替える (`sunshine-toggle on|off|status` も使える)
- ON にすると次の順で処理する
  1. 仮想ディスプレイ `HEADLESS-1` を作る
  2. サブ画面用のワークスペース (11〜20, 22) を `HEADLESS-1` へ移す
     (ON の間は `Super+Ctrl+数字` / `Super+Ctrl+D` で開くワークスペースも `HEADLESS-1` に出る)
  3. Moonlight 用のポート (TCP 47984 47989 48010 / UDP 47998 47999 48000 48002 48010) を開ける
  4. `systemctl --user start sunshine.service`
- OFF にすると逆順に戻す (ワークスペースは HDMI-A-1、繋がっていなければ eDP-1 へ)
- mac でも同じものを使う。ただし mac は仮想ディスプレイを作らず、eDP-1 をそのまま配信する。
  HDMI などの外部出力はすべて eDP-1 のミラーにする。
  Hyprland 起動時に `sunshine-toggle auto` が走り、外部出力が無ければ配信を ON にする

### 初回のペアリング

1. ON にした状態で、laptop 上で `https://localhost:47990/` を開いてログインする
   (Web UI のポートは外に開けていない)
2. iPad などで Moonlight を起動し、PIN で接続する

### 確認

- `systemctl --user status sunshine.service`
- `systemctl status sunshine-firewall.service` (ポートを開けている間だけ active)
- `sudo nixos-firewall-tool show`

## ライセンス

[Everyone'sWare](LICENSE)
