#!/bin/bash
set -euo pipefail

APP="/Applications/The Sims 2.app"
SEED_ROOT="$APP/Contents/Assets/TSData/Res/UserData"
SEED_TARGET="$SEED_ROOT/Neighborhoods"
MANAGER="$SEED_TARGET/NeighborhoodManager.package"
MANAGER_ORIGINAL="$SEED_TARGET/NeighborhoodManager.package.original-mac"
GAME_DATA="$HOME/Library/Containers/com.aspyr.sims2.appstore/Data/Library/Application Support/Aspyr/The Sims 2"
GAME_PARENT="$(dirname "$GAME_DATA")"
STAMP="$(date +%Y%m%d-%H%M%S)"

pause() {
  echo
  read -r -p "Нажмите Enter, чтобы закрыть окно..."
}
trap 'echo; echo "Восстановление остановлено из-за ошибки."; pause' ERR

SEED_BACKUP="$(find "$SEED_ROOT" -maxdepth 1 -type d -name 'Neighborhoods.backup-before-russian-*' -print | sort | head -n 1)"
GAME_BACKUP="$(find "$GAME_PARENT" -maxdepth 1 -type d -name 'The Sims 2.backup-before-russian-neighborhoods-*' -print | sort | head -n 1)"

if [ -z "$SEED_BACKUP" ] && [ -z "$GAME_BACKUP" ] && [ ! -f "$MANAGER_ORIGINAL" ]; then
  echo "Резервные копии не найдены."
  pause
  exit 1
fi

echo "Будут восстановлены исходные резервные копии."
read -r -p "Продолжить? [y/N] " answer
case "$answer" in
  y|Y|yes|YES|да|Да|ДА) ;;
  *) echo "Отменено."; pause; exit 0 ;;
esac

osascript -e 'tell application "The Sims 2" to quit' >/dev/null 2>&1 || true
sleep 2

if [ -f "$MANAGER_ORIGINAL" ]; then
  mv "$MANAGER_ORIGINAL" "$MANAGER"
fi

if [ -n "$SEED_BACKUP" ]; then
  CURRENT_BACKUP="$SEED_ROOT/Neighborhoods.current-before-restore-$STAMP"
  mkdir -p "$CURRENT_BACKUP" "$SEED_TARGET"
  for hood in N001 N002 N003; do
    if [ -e "$SEED_TARGET/$hood" ]; then
      mv "$SEED_TARGET/$hood" "$CURRENT_BACKUP/$hood"
    fi
    if [ -e "$SEED_BACKUP/$hood" ]; then
      mv "$SEED_BACKUP/$hood" "$SEED_TARGET/$hood"
    fi
  done
fi

if [ -n "$GAME_BACKUP" ]; then
  if [ -d "$GAME_DATA" ]; then
    mv "$GAME_DATA" "$GAME_DATA.russian-test-$STAMP"
  fi
  mv "$GAME_BACKUP" "$GAME_DATA"
fi

echo "Восстановление завершено."
pause
