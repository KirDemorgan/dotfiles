#!/usr/bin/env bash
# Забрать текущие настройки из домашней папки в репозиторий. Какие файлы брать: files.txt
set -euo pipefail
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[[ -n "${HOME:-}" && "$HOME" != / ]] || { echo "HOME не задан" >&2; exit 1; }

while IFS= read -r p; do
  [[ -z "$p" || "$p" == \#* ]] && continue
  [[ -e "$HOME/$p" ]] || { echo "нет файла, пропускаю: $p" >&2; continue; }
  rm -rf -- "$repo/home/$p"
  mkdir -p -- "$(dirname "$repo/home/$p")"
  cp -a -- "$HOME/$p" "$repo/home/$p"
done < "$repo/files.txt"

# секреты и мусор в репозиторий не попадают
find "$repo/home" \( -name '*.token' -o -name '*.key' -o -name '*.bak*' -o -name '__pycache__' \) -prune -exec rm -rf -- {} +
# личный путь заменяется на шаблон @HOME@ (install.sh подставит обратно)
{ grep -rIlF -- "$HOME" "$repo/home" || true; } | while IFS= read -r f; do
  sed -i "s|$HOME|@HOME@|g" "$f"
done
echo "Готово. Проверь изменения: git -C \"$repo\" status && git -C \"$repo\" diff"
