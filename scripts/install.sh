#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source /etc/os-release
[[ $EUID != 0 && $ID == ubuntu && $VERSION_ID == 26.04 && $(gnome-shell --version) == *" 50."* && $(uname -m) == x86_64 && $XDG_CURRENT_DESKTOP == *GNOME* ]] || { echo '需要 Ubuntu 26.04 x86_64 GNOME 50 桌面一般帳號'; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
while read -r id tag hash; do
  curl -fLsS --retry 2 "https://extensions.gnome.org/download-extension/$id.shell-extension.zip?version_tag=$tag" -o "$tmp/$id.zip"
  echo "$hash  $tmp/$id.zip" | sha256sum -c -
done < assets/extensions.txt
[[ ${1:-} != --download-only ]] || exit 0
[[ $# == 0 ]] || exit 2
sudo apt-get update
sudo apt-get install -y flatpak dconf-cli fonts-inter fonts-hack bibata-cursor-theme yaru-theme-gtk yaru-theme-icon ubuntu-wallpapers-resolute fcitx5
sudo flatpak remote-add --system --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
sudo flatpak install --system -y --or-update flathub io.missioncenter.MissionCenter
for bundle in "$tmp"/*.zip; do
  id=$(basename "$bundle" .zip)
  target="$HOME/.local/share/gnome-shell/extensions/$id"
  if [[ -d $target ]]; then
    python3 - "$bundle" "$target/metadata.json" <<'PY'
import sys,zipfile,json
with zipfile.ZipFile(sys.argv[1]) as z, open(sys.argv[2]) as f:
    if json.loads(z.read('metadata.json'))['version'] != json.load(f)['version']:
        sys.exit('現有擴充套件版本不同，請先備份並移出 '+sys.argv[2])
PY
  else
    gnome-extensions install "$bundle"
  fi
done
if [[ ! -x ~/.local/share/filee/application/Filee ]]; then
  curl -fLsS --retry 2 https://github.com/KnifeLemon/Filee/releases/download/v2.7.0/Filee-2.7.0-linux-x64.tar.gz -o "$tmp/filee.tar.gz"
  echo "1f0c014056cef1d7b5adef68702d5f0446db94dbc8d421fbd280df9fb1fe0e6f  $tmp/filee.tar.gz" | sha256sum -c -
  tar -xzf "$tmp/filee.tar.gz" -C "$tmp"
  installer=$(find "$tmp" -name install.sh -type f -print -quit)
  test -n "$installer"
  (cd "$(dirname "$installer")" && ./install.sh)
fi
echo '開啟 Filee 啟用 GNOME 游標選單，登出再登入後執行 apply.sh。'
