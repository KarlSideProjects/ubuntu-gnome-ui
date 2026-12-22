import configparser
import pathlib
import subprocess
import sys
from gi.repository import Gio, GLib

def settings(file):
    config = configparser.RawConfigParser()
    with open('assets/' + file) as f:
        config.read_file(f)
    for section in config.sections():
        for key, value in config.items(section):
            yield section, key, value

errors = []
def compare(key, current, expected):
    if not current or not GLib.Variant.parse(None, current, None, None).equal(
            GLib.Variant.parse(None, expected, None, None)):
        errors.append(key)

mc = {line.split(' ', 2)[1]: line.strip().split(' ', 2)[2] for line in sys.stdin}
for _, key, value in settings('mission.ini'):
    compare(key, mc.get(key), 'uint64 '+value if key.endswith('-u64') else value)
for section, key, value in settings('desktop.ini'):
    path = '/org/gnome/'+section+'/'+key
    compare(path, subprocess.check_output(['dconf','read',path], text=True).strip(), value)
background = Gio.Settings.new('org.gnome.desktop.background')
for key in ['picture-uri', 'picture-uri-dark']:
    path = Gio.File.new_for_uri(background.get_string(key)).get_path()
    if not path or pathlib.Path(path).read_bytes() != pathlib.Path('assets/wallpaper.png').read_bytes():
        errors.append(key)
if errors:
    sys.exit('不一致的項目：' + ', '.join(errors))
print('桌布、頭像、桌面設定、擴充套件和 Mission Center 設定比對通過。')
