#!/bin/bash
set -euo pipefail

APP="/Applications/The Sims 2.app"
HERE="$(cd "$(dirname "$0")" && pwd)"
INSTRUCTIONS="$HERE/00_СНАЧАЛА_ПРОЧТИ.txt"
PAYLOAD="$HERE/payload/Neighborhoods"
SEED_ROOT="$APP/Contents/Assets/TSData/Res/UserData"
SEED_TARGET="$SEED_ROOT/Neighborhoods"
MANAGER="$SEED_TARGET/NeighborhoodManager.package"
MANAGER_ORIGINAL="$SEED_TARGET/NeighborhoodManager.package.original-mac"
GAME_DATA="$HOME/Library/Containers/com.aspyr.sims2.appstore/Data/Library/Application Support/Aspyr/The Sims 2"
STAMP="$(date +%Y%m%d-%H%M%S)"
SEED_BACKUP="$SEED_ROOT/Neighborhoods.backup-before-russian-$STAMP"
GAME_BACKUP="$GAME_DATA.backup-before-russian-neighborhoods-$STAMP"

pause() {
  echo
  read -r -p "Нажмите Enter, чтобы закрыть окно..."
}
trap 'echo; echo "Установка остановлена из-за ошибки."; pause' ERR

if [ -f "$INSTRUCTIONS" ]; then
  open -a TextEdit "$INSTRUCTIONS" >/dev/null 2>&1 || open "$INSTRUCTIONS" >/dev/null 2>&1 || true
  echo "Перед установкой открыта инструкция: 00_СНАЧАЛА_ПРОЧТИ.txt"
  echo "Прочитайте её, затем вернитесь в это окно."
  echo
  read -r -p "Нажмите Enter, чтобы перейти к установке..."
  echo
fi

if [ ! -d "$APP" ]; then
  echo "Не найдена игра: $APP"
  pause
  exit 1
fi

for hood in N001 N002 N003; do
  if [ ! -f "$PAYLOAD/$hood/${hood}_Neighborhood.package" ]; then
    echo "Повреждён установочный архив: отсутствует $hood."
    pause
    exit 1
  fi
done
if [ ! -f "$PAYLOAD/NeighborhoodManager.package" ]; then
  echo "Повреждён установочный архив: отсутствует NeighborhoodManager.package."
  pause
  exit 1
fi

echo "Русские базовые городки The Sims 2 для macOS"
echo
echo "Будут заменены заводские шаблоны N001, N002, N003 и их менеджер."
echo "Текущая папка игры пользователя будет перемещена в резервную копию,"
echo "потому что перевод имён и описаний появляется лишь при создании новых городков."
echo "Ничего не удаляется безвозвратно."
echo
read -r -p "Продолжить? [y/N] " answer
case "$answer" in
  y|Y|yes|YES|да|Да|ДА) ;;
  *) echo "Отменено."; pause; exit 0 ;;
esac

osascript -e 'tell application "The Sims 2" to quit' >/dev/null 2>&1 || true
sleep 2

mkdir -p "$SEED_BACKUP" "$SEED_TARGET"
if [ -f "$MANAGER" ] && [ ! -f "$MANAGER_ORIGINAL" ]; then
  cp -p "$MANAGER" "$MANAGER_ORIGINAL"
fi
cp -p "$PAYLOAD/NeighborhoodManager.package" "$MANAGER"
for hood in N001 N002 N003; do
  if [ -e "$SEED_TARGET/$hood" ]; then
    mv "$SEED_TARGET/$hood" "$SEED_BACKUP/$hood"
  fi
  ditto "$PAYLOAD/$hood" "$SEED_TARGET/$hood"
done

if [ -d "$GAME_DATA" ]; then
  mv "$GAME_DATA" "$GAME_BACKUP"
fi

echo
echo "Готово. Оригинальные шаблоны сохранены здесь:"
echo "$SEED_BACKUP"
echo "Оригинальный менеджер сохранён здесь:"
echo "$MANAGER_ORIGINAL"
if [ -d "$GAME_BACKUP" ]; then
  echo
  echo "Предыдущие сохранения и настройки сохранены здесь:"
  echo "$GAME_BACKUP"
fi
echo
echo "Запускаю игру на русском языке..."
open -na "$APP" --args -l:Russian
pause
