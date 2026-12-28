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

# the next event, shared with the other Cabby apps (Cabpatch Home's clock)
NEXT=$(cat "$XDG_DATA_HOME/cabby/shared/cablife/next" 2>/dev/null)
[ "$NEXT" = "Tomorrow 4pm · Lesson with Ada" ] || fail "the next event shared: '$NEXT'"
ok "the next event, shared for Cabpatch Home"

# a new event on its card (n): its title; its start on wheels (Ctrl+D):
# three days on (Down, thrice), 7 (Right, Up twice from 9), pm (Right
# twice, Down), Enter; its end an hour after; Enter saves
PICK7PM="key right; key up; key up; key right; key right; key down;"
run "key n; wait 50; $(keys 'Choir') key ctrl+d; wait 50; key down; key down; key down; $PICK7PM $(shot picker) key enter; wait 50; $(shot card) key enter; wait 100; $(shot saved)"
grep -q "^saved Choir $(date -d '+3 days' +%Y-%m-%d) 19:00" "$WORK/out" || fail "the card: Choir, in three days at 7pm, saved"
grep -q "^start $(date -d '+3 days' +%Y-%m-%d) 1140 end $(date -d '+3 days' +%Y-%m-%d) 1200" "$WORK/out" || fail "its end, an hour after its start"
grep -q '"title":"Choir"' "$EVENTS" || fail "Choir kept"
ok "a new event on its card: what, and its start on wheels (its end an hour on), saved"

# over two days: its end (Ctrl+E) a day later; and the days it's on, each
# its own part: from its time on the first, until its time on the last
run "key n; wait 50; $(keys 'Camp') key ctrl+d; wait 50; key down; key enter; wait 50; key ctrl+e; wait 50; key down; key enter; wait 50; key enter; wait 100; key w; wait 50; $(shot two-days)"
grep -q "^saved Camp $(date -d '+1 day' +%Y-%m-%d) 09:00" "$WORK/out" || fail "over two days: Camp saved"
grep -q '"title":"Camp".*"long":2' "$EVENTS" || fail "over two days: kept as two ($(grep Camp "$EVENTS"))"
ok "an event over two days: from its start on the first, until its end on the last"

# menus that pop up: Repeats (at 440,250 on the card), Weekly (its fourth)
run "key n; wait 50; $(keys 'Piano') press 1 470 357; wait 50; $(shot repeats-menu) press 1 500 515; wait 50; $(shot repeats-chosen) key enter; wait 100"
grep -q '^chose repeats 3$' "$WORK/out" || fail "the Repeats menu: Weekly chosen"
grep -q '"title":"Piano".*"repeats":"weekly"' "$EVENTS" || fail "Piano kept as weekly"
ok "a menu that pops up for Repeats, its choice kept"

# a special day (What it is: Special day): the whole day, every year, red
run "key n; wait 50; $(keys 'Ada birthday') press 1 337 357; wait 50; press 1 700 430; wait 50; $(shot special-card) key enter; wait 100; $(shot special)"
grep -q '^chose kind 1$' "$WORK/out" || fail "What it is: a special day chosen"
grep -q '"title":"Ada birthday".*"repeats":"yearly"' "$EVENTS" || fail "a special day kept, every year"
grep -q '"title":"Ada birthday".*"kind":"day"' "$EVENTS" || fail "a special day kept as one"
ok "a special day: the whole day, every year"

# all day: its switch (its times, and its end, taken away)
run "key n; wait 50; $(keys 'Recital') press 1 783 172; wait 50; $(shot allday-card) key enter; wait 100"
grep -q '^saved Recital [0-9-]* *$' "$WORK/out" || fail "All day: Recital saved with no time"
ok "all day: a switch on the card"

# people: Manage (at the side), your name typed, kept
run "press 1 196 489; wait 50; key ctrl+a; $(keys 'Thomas') $(shot people) key enter; wait 100"
grep -q '"name":"Thomas"' "$XDG_DATA_HOME/cablife/people.json" || fail "your name kept ($(cat "$XDG_DATA_HOME/cablife/people.json" 2>/dev/null))"
ok "people: your name, kept"

# an alarm (the card's Alarm switch): kept for the desktop's ringer, at
# its reminder's time; and one ringing (as a phone's app is opened by one):
# Snooze sets it again, five minutes on
run "key n; wait 50; $(keys 'Practice') key ctrl+d; wait 50; key down; $PICK7PM key enter; wait 50; press 1 311 400; wait 50; $(shot alarm-card) key enter; wait 100"
ALARM=$(grep -l '^title Practice' "$XDG_DATA_HOME"/alarms/cablife-*.alarm 2>/dev/null | head -1)
[ -n "$ALARM" ] || fail "an alarm: kept for the desktop's ringer ($(ls "$XDG_DATA_HOME/alarms" 2>&1))"
Id=$(sed -n 's/^id //p' "$ALARM")
CABLIFE_TEST_RINGING="$Id" run "wait 50; $(shot ringing) press 1 600 470; wait 50"
grep -q "^alarm $Id Practice" "$WORK/out" && grep -q "^alarm snoozed$" "$WORK/out" || fail "an alarm ringing: its card, and Snooze"
ls "$XDG_DATA_HOME"/alarms/ | grep -q '_snooze' || fail "snoozed: set again ($(ls "$XDG_DATA_HOME/alarms"))"
ok "an alarm: set for its reminder's time, rung (as on a phone), snoozed"

# on a phone, the week: its > (an hour scrolled above the grid took its
# click), and the menu; a finger drawn up the month, the next month
CABBY_GUI_PHONE=412x860 run "key w; wait 50; pan 1 0 -300; wait 50; press 1 150 26; wait 50; press 1 360 26; wait 50; key escape; key m; wait 50; pan 1 0 -200; wait 50"
grep -q '^zone forward$' "$WORK/out" && grep -q '^showing ' "$WORK/out" || fail "on a phone: the week's >, the next three days ($(grep -E 'zone|showing' "$WORK/out" | head -5))"
grep -q '^zone menu$' "$WORK/out" || fail "on a phone: the week's menu"
# (the month after the one the week's > went into: near a month's end, the next)
Into=$(grep '^showing .* – ' "$WORK/out" | head -1 | awk '{print $(NF-1), $NF}')
grep -q "^showing $(date -d "15 $Into +1 month" +%B) " "$WORK/out" || fail "on a phone: a finger drawn up the month: the next"
ok "on a phone: the week's > and menu (with its hours scrolled), and a swipe to the next month"

# on a phone with its keyboard up (the window shorter, 412 by 520): the
# card's middle scrolls (a finger drawn up it), the field typed in comes
# into sight above the keyboard (Notes, by Tab), and Save stays at its foot
CABBY_GUI_PHONE=412x520 run "press 1 356 464; wait 80; $(keys 'Gig') pan 1 0 -300; wait 50; $(shot phone-scrolled) key tab; key tab; $(keys 'bring the amp') wait 50; $(shot phone-notes) press 1 340 465; wait 100"
grep -q '^saved Gig ' "$WORK/out" || fail "on a phone, with its keyboard: Save at the card's foot ($(grep -E '^zone|^saved' "$WORK/out" | tail -4))"
grep -q '"title":"Gig".*"notes":"bring the amp"' "$EVENTS" || fail "on a phone, with its keyboard: Notes typed in, scrolled to"
ok "on a phone, with its keyboard up: the card scrolls, the field typed in in sight, Save at its foot"

# the views: week, agenda, month
# on a phone (a pretend one: CABBY_GUI_PHONE): no side, the week as three
# days, and a round + for a new event, at the foot (412 by 860: its middle
# at 356, 804), its card fitting the screen
CABBY_GUI_PHONE=412x860 run "$(shot phone-month) key w; wait 50; $(shot phone-week) key g; wait 50; $(shot phone-agenda) press 1 356 804; wait 50; $(keys 'Lunch') $(shot phone-card) key enter; wait 100; press 1 360 26; wait 50; $(shot phone-menu) press 1 300 72; wait 50; $(shot phone-people)"
grep -q '^chose menu 0$' "$WORK/out" || fail "on a phone: the menu (at the bar's right), People…"
grep -q '^saved Lunch' "$WORK/out" || fail "on a phone: the round + for a new event, saved"
ok "on a phone: no side, three days in the week, a round + for a new event"

run "key w; wait 50; $(shot week) key g; wait 50; $(shot agenda) key m; wait 50"
ok "the week, what's coming, and the month"

# a calendar hidden (Teaching, at the side) is kept so
run "press 1 80 427; wait 50"
grep -q '^calendar Teaching .* no$' "$XDG_CONFIG_HOME/cablife/settings" || fail "Teaching hidden, and kept ($(cat "$XDG_CONFIG_HOME/cablife/settings" 2>/dev/null))"
ok "a calendar hidden at the side, and kept so"
# ---- a household: one home invites (People, Invite someone: its code),
# the other joins with the code; an event made in the first is in the
# second, and each one's name in the other's people. (The script's clock
# is its own, moved on by its waits: the timers that sync; pauses are
# real time, for the server to answer.) On a sync server
# of Cabweb's own (CABWEB_SYNC: cabweb-sync), each home with an account
# of its own there, in a keyring of its own (gnome-keyring)
SYNCER=${CABWEB_SYNC:-}
KEYRING=0
if command -v gnome-keyring-daemon >/dev/null && command -v dbus-run-session >/dev/null; then
	# (only if it starts here: in some containers, Arch's for one, it can't
	# drop the capabilities it means to, and stops)
	if echo -n test | HOME="$WORK" dbus-run-session -- gnome-keyring-daemon --unlock --components=secrets >/dev/null 2>&1; then
		KEYRING=1
	fi
fi
if [ -n "$SYNCER" ] && [ -x "$SYNCER" ] && [ $KEYRING = 1 ]; then
	S=$WORK/server
	PORT=$((20000 + $(od -An -N2 -tu2 /dev/urandom | tr -d ' ') % 20000))
	"$SYNCER" serve --here --port "$PORT" --folder "$S" >"$WORK/server.out" 2>&1 &
	SERVER=$!
	trap 'kill $SERVER 2>/dev/null; rm -rf "$WORK"' EXIT
	sleep 0.5
	printf 'use secrets\n\nint main {\n\tprintln secrets.make_key\n}\n' >"$WORK/key.cby"
	# (a home: its own HOME, its keyring unlocked as each run starts)
	in_home() {
		H=$1; shift
		env HOME="$H" XDG_CONFIG_HOME="$H/.config" XDG_DATA_HOME="$H/.local/share" dbus-run-session -- \
			sh -c 'echo -n test | gnome-keyring-daemon --unlock --components=secrets >/dev/null; exec "$@"' sh "$@"
	}
	for Who in thomas wife; do
		mkdir -p "$WORK/$Who"
		Token=$("$SYNCER" new-account --folder "$S" | sed -n 3p | tr -d ' ')
		in_home "$WORK/$Who" cabby "$HERE/seed_sync.cby" "http://localhost:$PORT" "$Token" "$(cabby "$WORK/key.cby")" || fail "seeding $Who's sync"
	done
	life_in() { Who=$1; shift; CABBY_GUI_SCRIPT="wait 200; $1 close" in_home "$WORK/$Who" timeout 90 "$LIFE" >"$WORK/out" 2>&1 || fail "the window, $Who's: $1"; }
	# Thomas: his name, then an invitation (Manage, Invite someone)
	life_in thomas "wait 2100; pause 2000; wait 100; press 1 196 489; wait 50; key ctrl+a; $(keys 'Thomas') press 1 370 382; pause 2500; wait 100; $(shot invited) key escape; wait 50;"
	cp "$WORK/out" "$WORK/invite.out"
	Code=$(sed -n 's/^household invite \([A-Z0-9-]*\)$/\1/p' "$WORK/out")
	[ -n "$Code" ] || fail "an invitation made: its code"
	# his wife: her name, the code typed, Join
	life_in wife "wait 2100; pause 2000; wait 100; press 1 196 489; wait 50; key ctrl+a; $(keys 'Ada') press 1 488 456; wait 50; $(keys "$Code") press 1 729 452; pause 2500; wait 100; $(shot joined) key escape; pause 2500; wait 100;"
	grep -q '^household join ok$' "$WORK/out" || fail "joined with the code ($Code)"
	ok "a household: an invitation made, and taken with its code"
	# Thomas makes an event; it's in hers
	life_in thomas "wait 2100; pause 2000; wait 100; key a; $(keys 'Family dinner tomorrow 6pm') key enter; wait 4500; pause 2500; wait 100;"
	cp "$WORK/out" "$WORK/thomas.out"
	life_in wife "wait 2100; pause 3000; wait 100; $(shot household-month)"
	grep -q '"title":"Family dinner"' "$WORK/wife/.local/share/cablife/events.json" || fail "Thomas's event, in his wife's calendar ($(cat "$WORK/invite.out" "$WORK/thomas.out"))"
	grep -q '"name":"Thomas"' "$WORK/wife/.local/share/cablife/people.json" || fail "Thomas, in his wife's people"
	grep -q '^shown 2[0-9-]* Family dinner$' "$WORK/out" || fail "Thomas's event, shown in hers"
	[ "$(grep -o '"color":"[^"]*"' "$WORK/wife/.local/share/cablife/people.json" | sort -u | wc -l)" = 2 ] || fail "a color each ($(cat "$WORK/wife/.local/share/cablife/people.json"))"
	! grep -rq "Family dinner" "$S" || fail "the server can read the household's events"
	ok "an event made in one home is in the other's; each one's people; the server can't read them"
else
	echo "(a household skipped: it needs CABWEB_SYNC, cabweb-sync, and a gnome-keyring that starts here)"
fi
echo "all passed"
