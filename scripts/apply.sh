#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source /etc/os-release
[[ $EUID != 0 && $ID == ubuntu && $VERSION_ID == 26.04 && $(gnome-shell --version) == *" 50."* && $XDG_CURRENT_DESKTOP == *GNOME* ]] || exit 1
app=io.missioncenter.MissionCenter
flatpak info --system "$app" >/dev/null
mapfile -t ids < <(cut -d' ' -f1 assets/extensions.txt)
ids+=(ubuntu-dock@ubuntu.com ding@rastersoft.com filee-donut@filee.sh)
data="$HOME/.local/share/ubuntu-gnome-ui"
profile="$HOME/.config/burn-my-windows/profiles/1797663935684668.conf"
account=(gdbus call --system --dest org.freedesktop.Accounts --object-path "/org/freedesktop/Accounts/User$(id -u)")
icon() { "${account[@]}" --method org.freedesktop.DBus.Properties.Get org.freedesktop.Accounts.User IconFile | cut -d"'" -f2; }
mc() { flatpak run --command=gsettings "$app" "$1" "$app" "${@:2}"; }
mode=${1:---check}
if [[ $mode == --apply ]]; then
  for id in "${ids[@]}"; do gnome-extensions info "$id" >/dev/null; done
  test -f /usr/share/icons/Bibata-Modern-Ice/cursors/left_ptr || test -f ~/.local/share/icons/Bibata-Modern-Ice/cursors/left_ptr
  test -f /usr/share/backgrounds/osselo-Ask_a_friend.jpg
  if flatpak ps --columns=application | grep -Fx "$app"; then echo '請先關閉 Mission Center'; exit 1; fi
  umask 077
  mkdir -p "$data"
  backup=$(mktemp -d "$data/backup.XXXXXXXX")
  echo "備份位置 $backup"
  dconf dump /org/gnome/ > "$backup/gnome.ini"
  old=$(icon)
  if [[ -f $old ]]; then cp "$old" "$backup/avatar.png"; fi
  mc list-recursively > "$backup/mission.txt"
  for path in "$profile" "$data/wallpaper.png" "$HOME/.face"; do
    if [[ -e $path ]]; then cp -L "$path" "$backup/"; fi
  done
  install -Dm644 assets/glide.conf "$profile"
  install -m644 assets/wallpaper.png "$data/wallpaper.png"
  install -m644 assets/avatar.png "$HOME/.face"
  "${account[@]}" --method org.freedesktop.Accounts.User.SetIconFile "$HOME/.face"
  dconf load /org/gnome/ < assets/desktop.ini
  uri=$(python3 -c 'import pathlib,sys;print(pathlib.Path(sys.argv[1]).as_uri())' "$data/wallpaper.png")
  for key in picture-uri picture-uri-dark; do gsettings set org.gnome.desktop.background "$key" "$uri"; done
  dconf write /org/gnome/shell/extensions/burn-my-windows/active-profile "'$profile'"
  while IFS='=' read -r key value; do
    [[ -z $value ]] || mc set "$key" "$value"
  done < assets/mission.ini
  gsettings set org.gnome.shell disable-user-extensions false
  for id in "${ids[@]}"; do gnome-extensions enable "$id"; done
  echo '請登出再登入後執行 --check'
  exit 0
fi
[[ $mode == --check ]] || exit 2
active=$(gnome-extensions list --active)
for id in "${ids[@]}"; do grep -Fx "$id" <<< "$active"; done
cmp assets/avatar.png "$(icon)"
cmp assets/glide.conf "$(dconf read /org/gnome/shell/extensions/burn-my-windows/active-profile | tr -d "'")"
mc list-recursively | python3 scripts/check.py
