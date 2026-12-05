#!/bin/sh
# The story holds together: a bot plays from the title's STORY through
# the week (Tuesday evening's walk home, three days of cutscenes, the day
# job, the walk home, the evening (where it must play the slop ROM and post
# a review before it can log off), the porch, the storm, Friday's clear night) to the
# mirror. ENDING=1: from after the mirror, the potluck,
# Sunday's forum and the credits, to the end. Screenshots in build/story/a7800/.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
A7800=${A7800:-$HOME/Software/a7800/mame64}
OUT="$ROOT/build/story"
rm -rf "$OUT"; mkdir -p "$OUT"
cd "$(dirname "$A7800")"
LOG=$("$A7800" a7800 -cart "$ROOT/build/myac.a78" -video none -sound none -nothrottle \
  -snapshot_directory "$OUT" -autoboot_script "$ROOT/tools/emu/storytest.lua" \
  -skip_gameinfo -nomouse 2>&1 | grep -E "^frame|^day|^result")
echo "$LOG" | grep -v "^result"
R=$(echo "$LOG" | sed -n 's/^result //p')
WANT=31; [ -n "$ENDING" ] && WANT=37
# each evening with a release: logging off is refused until the review's posted
REFUSED=$(echo "$LOG" | grep -c "log off refused")
POSTED=$(echo "$LOG" | grep -c "review posted (1)")
NEED=3; [ -n "$ENDING" ] && NEED=0
if [ "$REFUSED" != $NEED ] || [ "$POSTED" != $NEED ]; then
  echo "story test: FAIL (log off refused $REFUSED, reviews posted $POSTED, of $NEED)"; exit 1
fi
case "$R" in
  "$WANT "[0-9]*) echo "story test: PASS (step $WANT in $(echo "$R" | awk '{printf "%.0f", $2 / 60}') s)" ;;
  *) echo "story test: FAIL ($R)"; exit 1 ;;
esac
