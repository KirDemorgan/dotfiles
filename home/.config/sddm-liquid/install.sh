#!/usr/bin/env bash
# Устанавливает тему входа и расстановку мониторов для SDDM. Службу входа не перезапускает.
#   ./build.sh ~/.cache/sddm-liquid/liquid
#   sudo ./install.sh ~/.cache/sddm-liquid/liquid
# Откат: sudo rm /etc/sddm.conf.d/10-liquid.conf
set -euo pipefail
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
built="${1:?укажи папку собранной темы}"
theme=/usr/share/sddm/themes/liquid
conf=/etc/sddm.conf.d/10-liquid.conf

die() { echo "СТОП: $*" >&2; exit 1; }
[[ $EUID -eq 0 ]] || die "нужен запуск через sudo"
for f in Main.qml metadata.desktop theme.conf background.jpg blurred.jpg; do
    [[ -s "$built/$f" ]] || die "в собранной теме нет $f"
done
[[ -x /usr/bin/sddm-greeter-qt6 ]] || die "нет sddm-greeter-qt6"

echo "== 1. xorg-xrandr"
pacman -S --needed xorg-xrandr

echo "== 2. тема"
if [[ -e $theme ]]; then mv "$theme" "/var/tmp/sddm-liquid.bak-$(date +%Y%m%d-%H%M%S)"; fi
install -d -m 755 "$theme"
for f in Main.qml metadata.desktop theme.conf background.jpg blurred.jpg; do
    install -m 644 "$built/$f" "$theme/$f"
done

echo "== 3. расстановка мониторов"
sh -n "$src/Xsetup" || die "ошибка синтаксиса Xsetup"
install -D -m 755 "$src/Xsetup" /etc/sddm/liquid-xsetup

echo "== 4. настройка SDDM"
install -d -m 755 /etc/sddm.conf.d
printf '%s\n' '[Theme]' 'Current=liquid' '' '[X11]' 'DisplayCommand=/etc/sddm/liquid-xsetup' > "$conf"
chmod 644 "$conf"

echo "== проверка"
ls -l "$theme" /etc/sddm/liquid-xsetup "$conf"
cat "$conf"
echo "ГОТОВО. Новый экран входа появится после перезагрузки."
echo "Откат: sudo rm $conf"
