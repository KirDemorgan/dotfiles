#!/usr/bin/env bash
# Разложить настройки по домашней папке. Прежние файлы сначала сохраняются в резервную копию.
# Пакеты не ставит и sudo не использует.
#   ./install.sh --dry-run   показать, что будет сделано
#   ./install.sh             установить
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
dry=0
case "${1:-}" in
  "") ;;
  --dry-run) dry=1 ;;
  *) echo "использование: $0 [--dry-run]" >&2; exit 2 ;;
esac
[[ $EUID -ne 0 ]] || { echo "Запускай без sudo." >&2; exit 1; }
[[ "$HOME" =~ ^/[A-Za-z0-9._/-]+$ ]] || { echo "Необычный путь HOME, установка остановлена." >&2; exit 1; }
backup="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

while IFS= read -r p; do
  [[ -z "$p" || "$p" == \#* ]] && continue
  src="$repo/home/$p" dst="$HOME/$p"
  [[ -e "$src" ]] || continue
  if ((dry)); then echo "[проверка] $p"; continue; fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    mkdir -p -- "$(dirname "$backup/$p")"
    mv -- "$dst" "$backup/$p"
  fi
  mkdir -p -- "$(dirname "$dst")"
  cp -a -- "$src" "$dst"
  { grep -rIlF -- '@HOME@' "$dst" || true; } | while IFS= read -r f; do
    sed -i "s|@HOME@|$HOME|g" "$f"
  done
done < "$repo/files.txt"

((dry)) && exit 0
echo "Установлено. Резервная копия прежних файлов (если были): $backup"
echo "Дальше см. README.md: пакеты, мониторы, тёмная тема."
