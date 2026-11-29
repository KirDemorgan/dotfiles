# dotfiles: Hyprland + Quickshell «liquid glass»

Настройки рабочего стола для Arch Linux: Hyprland (конфиг на Lua), оболочка на Quickshell
(бар, лаунчер, уведомления, обои, скриншоты), стекло `acrylic`.

## Установка

```bash
sudo pacman -S --needed - < packages/pacman.txt
./install.sh --dry-run
./install.sh
```

Затем выйти из Hyprland и войти снова.

`install.sh` копирует файлы из `home/`, подставляет вместо `@HOME@` твою домашнюю папку,
а прежние файлы переносит в `~/.dotfiles-backup/`.

Тёмная тема для GTK-программ:

```bash
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
gsettings set org.gnome.desktop.interface gtk-theme Adwaita-dark
```

## Под своё железо

| Что | Где |
|---|---|
| Мониторы (сейчас DP-1 слева, DP-3 в центре, DP-2 вертикально) | `.config/hypr/hyprland.lua`, раздел «МОНИТОРЫ» |
| Номера рабочих столов по мониторам | `wsBase` в `hyprland.lua`, `quickshell/lite/Mango.qml`, `.local/bin/mmsg` |
| Основной монитор | `quickshell/lite/Theme.qml`, `quickshell/lock/Theme.qml`, `.local/bin/wallpick` |
| Обход сбоя DP-1 на NVIDIA при входе (на другом компьютере проверь или убери из автозапуска) | `.local/bin/fix-dp1` |
| Переменные NVIDIA | раздел «ОКРУЖЕНИЕ» в `hyprland.lua` |
| Скрытые аудиовходы | `.config/wireplumber/...` (на другом компьютере этот файл не нужен) |
| Город для погоды | `quickshell/lite/Weather.qml` |

## Dolphin

Стеклянная тема Kvantum включается только для Dolphin. После установки выполни
`systemctl --user daemon-reload` и войди в сеанс заново.

## Экран входа

Тема SDDM в `.config/sddm-liquid/`. Фон собирается из нынешних обоев (нужен `jq`), картинка в репозиторий не входит.
Расстановка в `Xsetup` рассчитана на три монитора автора, под своё железо её нужно изменить или оставить пустой.

```bash
~/.config/sddm-liquid/build.sh ~/.cache/sddm-liquid/liquid
sudo ~/.config/sddm-liquid/install.sh ~/.cache/sddm-liquid/liquid
```

Изменения видны после перезагрузки. После смены обоев повтори обе команды.
Откат из текстовой консоли (`Ctrl+Alt+F3`): `sudo rm /etc/sddm.conf.d/10-liquid.conf`, затем перезагрузка.

## Режим «ноутбук»

`Super+Shift+O` временно отключает центральный монитор DP-3, если он переключён на другой компьютер.
Занятые столы 1–10 переезжают на свободные столы боковых мониторов, повторное нажатие возвращает всё назад.
Имя и режим монитора заданы в `.local/bin/laptop-mode` и должны совпадать с `hyprland.lua`.

## Обновление репозитория

После изменений в системе:

```bash
./sync.sh
git status
git diff
```

Список отслеживаемых файлов находится в `files.txt`. Перед каждым коммитом просматривай изменения.

## Основные клавиши

`Super+Space` — лаунчер · `Super+Enter` — терминал · `Super+Q` — закрыть окно ·
`Super+/` — все клавиши · `Super+Ctrl+Shift+←/→` — окно на соседний монитор ·
боковые кнопки мыши — соседний рабочий стол.

## Что не работает или выключено

- Автоматическое затемнение, блокировка, выключение экранов и сон выключены намеренно.
- Блокировка экрана выключена (`.local/bin/lock` только показывает уведомление).
- ИИ-помощник из исходной темы удалён.
- Значок сети только показывает состояние; NetworkManager не нужен.

## Авторство и лицензия

Основа оболочки — тема «mango + Quickshell lite», используется с разрешения автора. Скриншотилка перенесена из
[iNiR](https://github.com/snowarch/iNiR) (GPL-3.0). Подробности в [NOTICE.md](NOTICE.md),
текст лицензии в [LICENSES/GPL-3.0.txt](LICENSES/GPL-3.0.txt).
