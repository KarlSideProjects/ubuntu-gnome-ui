---
name: ubuntu-gnome-ui
description: Ubuntu 重灌或新機設定時，還原 Karl 的 GNOME 深色藍色玻璃桌面、兔兔與 P 助桌布及頭像，安裝 Mission Center，或唯讀比對這套設定。適用 Ubuntu 26.04 x86_64 GNOME 50。
---

# 還原 Ubuntu 桌面

使用繁體中文。先辨別使用者要檢查或套用。只檢查時只執行第 3 步的 --check。要求完整還原時，下列項目全是硬性規定。任何缺件或驗證失敗都要列出，不可省略後宣告成功。從本檔所在目錄執行，使用登入桌面的普通帳號。不要用 sudo 執行整份腳本。

## 必須還原的差異

以 Ubuntu 26.04.1 的 Ubuntu 工作階段、GNOME Shell 50.1 為基準。精確參數見 [桌面設定](assets/desktop.ini) 和 [動效設定](assets/glide.conf)。

| 項目 | Ubuntu 原始狀態 | 目標 |
|---|---|---|
| 外觀 | Yaru、橘色、預設明暗 | GTK 與圖示 Yaru-blue-dark、藍色、偏好深色 |
| 字型與滑鼠 | Ubuntu Sans 11、Sans 11、Ubuntu Sans Mono 11、Yaru | Inter 10、文件 Inter 11、Hack 10、Bibata Modern Ice 24。原機 Hack 缺字型檔，重灌須補齊，字形可能略異 |
| 桌面 | 系統背景與帳號頭像 | 亮暗模式皆用兔兔與 P 助桌布，縮放填滿。鎖定背景指定 Ask a friend。帳號頭像使用隨附的 256 像素 PNG，供登入與權限視窗共用 |
| Dock | 左側長條 | 底部浮動、自動隱藏、44 像素、動畫 210 毫秒、不顯示掛載磁碟、保留垃圾桶 |
| 檔案與視窗 | 圖示檢視、左側無圖示 | 清單檢視、桌面隱藏家目錄、左側圖示、右側最小化／最大化／關閉 |
| 額外視效 | Ubuntu 未預裝這四項效果 | Blur my Shell 80 的 Liquid Glass 頂欄和 Dock、總覽圓角 24、Just Perfection 38 頂欄高 34、Rounded Window Corners Reborn 25 圓角 16 與淡藍細框、Burn My Windows 49 的 Glide 210 毫秒與 0.955 倍縮放 |
| 互動與監控 | 額外安裝 | Kimpanel 92、Fcitx5、Filee 游標選單、Flathub 系統版 Mission Center。保留 [監控設定](assets/mission.ini) 的效能頁、CPU、網路與容量單位 |

只移植桌面外觀和上述互動。保留新機的語言、輸入法字典、螢幕配置、快捷鍵及個人檔案。不要把 KDE 模組、整份舊 dconf、舊帳號路徑或應用程式歷史搬過去。

## 1. 檢查新機並安裝

全新 Ubuntu Desktop 需先登入 Ubuntu GNOME 工作階段。有其他版本時停止套用，先核對擴充套件和資料格式，不能關閉版本檢查。先儲存工作，準備兩次手動登出。公開儲存庫可直接下載，無須登入 GitHub。

~~~bash
sudo apt-get update
sudo apt-get install -y git curl python3-gi
mkdir -p "$HOME/.codex/skills"
git clone https://github.com/KarlSideProjects/ubuntu-gnome-ui.git "$HOME/.codex/skills/ubuntu-gnome-ui"
~~~

若技能已存在，跳過 clone。以下每次重登都從技能根目錄開始。

~~~bash
cd "$HOME/.codex/skills/ubuntu-gnome-ui"
cat /etc/os-release
uname -m
gnome-shell --version
echo "$XDG_CURRENT_DESKTOP $XDG_SESSION_TYPE"
bash scripts/install.sh
~~~

[安裝腳本](scripts/install.sh) 使用 [版本與 SHA-256 清單](assets/extensions.txt) 下載五個 GNOME 官方站套件，校驗失敗就停止。遇到不同版本，先備份該擴充套件目錄，停用並移出後再執行。腳本會安裝字型、游標、Yaru、桌布套件、Fcitx5、Flatpak 和 [Filee](https://github.com/KnifeLemon/Filee/releases/tag/v2.7.0)。Filee 使用一般帳號安裝。啟動 Filee，開啟 Triggers 的手勢偵測與登入自啟。第一次登出再登入，讓 Shell 載入新套件。

Mission Center 必裝。腳本已包含以下指令，若安裝中斷可單獨補跑。原機版本 1.2.0，新機使用 stable，必須確認設定鍵相容。

~~~bash
sudo apt-get install -y flatpak
sudo flatpak remote-add --system --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
sudo flatpak install --system -y --or-update flathub io.missioncenter.MissionCenter
flatpak info --system io.missioncenter.MissionCenter
~~~

## 2. 套用並重登

關閉 Mission Center。先確認要套用的帳號，頭像會同步影響登入與驗證視窗。記下腳本輸出的備份目錄。備份只留在本機，不能提交。套用時會啟用使用者擴充套件，既有停用總開關的使用者需留意。

~~~bash
cd "$HOME/.codex/skills/ubuntu-gnome-ui"
whoami
bash scripts/apply.sh --apply
~~~

若缺 filee-donut@filee.sh，檢查 Filee 的 GNOME-WAYLAND.md 與安裝狀態，修好並重登後重試。若使用 Fcitx5，執行下列指令設定自動啟動，保留已有設定。Dock 釘選順序依原機如下。先確認五個應用程式都存在，缺少時回報並補齊後再設定，避免空白圖示。

~~~bash
mkdir -p "$HOME/.config/autostart"
cp -n /usr/share/applications/org.fcitx.Fcitx5.desktop "$HOME/.config/autostart/"
python3 - <<'PY'
from gi.repository import Gio, GioUnix
apps = 'firefox_firefox.desktop google-chrome.desktop org.gnome.Nautilus.desktop org.gnome.Rhythmbox3.desktop org.gnome.Yelp.desktop'.split()
missing = [a for a in apps if not GioUnix.DesktopAppInfo.new(a)]
if missing:
    raise SystemExit('缺少啟動項目 ' + ', '.join(missing))
if not Gio.Settings.new('org.gnome.shell').set_strv('favorite-apps', apps):
    raise SystemExit('無法寫入釘選清單')
PY
~~~

若新機只裝了基本桌面，按缺少的項目補裝後重跑上方釘選步驟。Google Chrome 使用官方 amd64 套件。

~~~bash
sudo apt-get install -y nautilus rhythmbox yelp
snap list firefox || sudo snap install firefox
if ! test -f /usr/share/applications/google-chrome.desktop; then
  chrome_dir=$(mktemp -d)
  curl -fLsS https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -o "$chrome_dir/chrome.deb" &&
    sudo apt-get install -y "$chrome_dir/chrome.deb"
fi
~~~

第二次登出再登入。不要強制結束 GNOME Shell。

## 3. 驗收

~~~bash
cd "$HOME/.codex/skills/ubuntu-gnome-ui"
bash scripts/apply.sh --check
gsettings get org.gnome.shell favorite-apps
fc-match Inter
fc-match Hack
flatpak info --system --show-origin io.missioncenter.MissionCenter
~~~

核對釘選順序、兩種字型、來源 flathub，檢查 [比對程式](scripts/check.py) 輸出。另執行下列指令開啟監控，確認效能頁 CPU 圖表有更新後關閉。

~~~bash
flatpak run io.missioncenter.MissionCenter
~~~

目視確認桌布、底部 Dock 自動隱藏、頂欄玻璃、視窗圓角與關閉動畫、檔案清單、輸入候選面板。按住 Ctrl 拖曳檔案測試 Filee 選單，移出選單再放開。最後使用一次權限測試，查看兔兔與白色 P 助後按取消，不輸入密碼。取消造成非零結束碼屬預期。

~~~bash
pkcheck --action-id org.freedesktop.policykit.exec --process $$ --allow-user-interaction
~~~

分別回報指令比對、畫面驗收與未完成項目。GNOME 若拒絕擷取畫面，請使用者目視確認，不得以頭像檔一致代替視窗驗證。

## 需要回復時

使用這次套用前記下的備份，先關閉 Mission Center。下面只合併先前有值的 GNOME 設定，未設定過的鍵須依 desktop.ini 逐鍵用 dconf reset 還原。不要清空整個帳號設定。

~~~bash
read -r -p '本次備份目錄：' backup
test -f "$backup/gnome.ini" && dconf load /org/gnome/ < "$backup/gnome.ini"
if test -f "$backup/avatar.png"; then
  install -m644 "$backup/avatar.png" "$HOME/.face"
  gdbus call --system --dest org.freedesktop.Accounts --object-path "/org/freedesktop/Accounts/User$(id -u)" --method org.freedesktop.Accounts.User.SetIconFile "$HOME/.face"
fi
~~~

依 mission.txt 還原曾改過的鍵，例如 flatpak run --command=gsettings io.missioncenter.MissionCenter reset io.missioncenter.MissionCenter performance-selected-page 可回預設值。若備份有舊桌布或動效檔，複製回原處。此步不移除套件，不會自動復原所有變更。

## 授權

本專案的原創腳本、設定和文件採用 [MIT 授權](LICENSE)。粉紅兔兔與白色 P 助角色版權 © kanahei。頭像與桌布均非本專案所有，不適用 MIT，詳見[圖片版權與來源](assets/README.md)。第三方軟體及擴充套件各自沿用原授權。
