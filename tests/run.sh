#!/bin/sh
# CabLife's tests: its parts (tests/parts.cby: days and times read as
# people write them, repeats, merging, reminders), then its window run by
# a script with no screen, on a home of its own: events added quickly and
# on their card, a calendar hidden, and what it keeps checked.
#
#   tests/run.sh ./cablife [where-to-put-the-pictures]
set -eu
export CABBY_LOOK="$(cd "$(dirname "$0")" && pwd)/look"
LIFE=${1:-./cablife}
case $LIFE in /*) ;; *) LIFE=$PWD/$LIFE ;; esac
SHOTS=${2:-}
HERE=$(cd "$(dirname "$0")" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
export HOME=$WORK/home XDG_CONFIG_HOME=$WORK/home/.config XDG_DATA_HOME=$WORK/home/.local/share CABLIFE_TELL=1 LANG=C.UTF-8
mkdir -p "$HOME"
EVENTS=$XDG_DATA_HOME/cablife/events.json
fail() { echo "FAIL: $*"; echo "--- what it said"; cat "$WORK/out"; exit 1; }
ok() { echo "ok   $*"; }
shot() { [ -n "$SHOTS" ] && echo "shot $SHOTS/$1.png;" || true; }
# (keys typed one by one: the script's "key"s for each letter of $1)
keys() { printf '%s' "$1" | sed 's/./key &; /g; s/key  ;/key space;/g'; }
run() { CABBY_GUI_SCRIPT="wait 200; $1 close" timeout 60 "$LIFE" >"$WORK/out" 2>&1 || fail "the window: $1"; }

cabby "$HERE/parts.cby" || fail "its parts"

# adding quickly, from the bar (a): a lesson tomorrow at 4pm, and a whole day
run "key a; $(keys 'Lesson with Ada tomorrow 4pm') key enter; wait 100; key a; $(keys 'Holiday 28 Dec') key enter; wait 100; $(shot month)"
grep -q '^added Lesson with Ada .* 16:00$' "$WORK/out" || fail "added quickly: Lesson with Ada, tomorrow at 4pm"
grep -q '^added Holiday .*-12-28 *$' "$WORK/out" || fail "added quickly: Holiday, the whole of 28 Dec"
grep -q '"title":"Lesson with Ada"' "$EVENTS" || fail "kept in events.json"
ok "added quickly from the bar: a time, and a whole day; kept"

# a new event on its card (n): its title, Tab, a day, Tab, a time; Enter saves
run "key n; wait 50; $(keys 'Choir') key tab; key ctrl+a; $(keys 'next friday') key tab; $(keys '7pm') wait 50; $(shot card) key enter; wait 100; $(shot saved)"
grep -q '^saved Choir .* 19:00' "$WORK/out" || fail "the card: Choir, next friday at 7pm, saved"
grep -q '"title":"Choir"' "$EVENTS" || fail "Choir kept"
ok "a new event on its card: what, the day and the time typed, saved"

# the views: week, agenda, month
# on a phone (a pretend one: CABBY_GUI_PHONE): no side, the week as three
# days, and a round + for a new event, at the foot (412 by 860: its middle
# at 356, 804), its card fitting the screen
CABBY_GUI_PHONE=412x860 run "$(shot phone-month) key w; wait 50; $(shot phone-week) press 1 356 804; wait 50; $(keys 'Lunch') $(shot phone-card) key enter; wait 100"
grep -q '^saved Lunch' "$WORK/out" || fail "on a phone: the round + for a new event, saved"
ok "on a phone: no side, three days in the week, a round + for a new event"

run "key w; wait 50; $(shot week) key g; wait 50; $(shot agenda) key m; wait 50"
ok "the week, what's coming, and the month"

# a calendar hidden (Teaching, at the side) is kept so
run "press 1 80 427; wait 50"
grep -q '^calendar Teaching .* no$' "$XDG_CONFIG_HOME/cablife/settings" || fail "Teaching hidden, and kept ($(cat "$XDG_CONFIG_HOME/cablife/settings" 2>/dev/null))"
ok "a calendar hidden at the side, and kept so"
echo "all passed"
