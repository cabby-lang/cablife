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

# an event clicked: shown on a card of its own (Agenda, its first row),
# not its card to change; Escape shuts it; clicked again, Edit (e) opens
# its card, where it's saved (a home of its own, no holidays,
# so it's the first row)
(
	export HOME=$WORK/view XDG_CONFIG_HOME=$WORK/view/.config XDG_DATA_HOME=$WORK/view/.local/share
	mkdir -p "$XDG_CONFIG_HOME/cablife"
	echo "holidays none" >"$XDG_CONFIG_HOME/cablife/settings"
	run "key a; $(keys 'Lesson with Ada tomorrow 4pm') key enter; wait 100; press 1 1040 36; wait 50; press 1 480 104; wait 50; $(shot view) key escape; wait 50; press 1 480 104; wait 50; key e; wait 50; $(shot view-edit) key enter; wait 100"
	grep -q "^viewing Lesson with Ada$" "$WORK/out" || fail "an event clicked: shown ($(grep -E '^(viewing|zone)' "$WORK/out" | head -3))"
	grep -q "^saved Lesson with Ada " "$WORK/out" || fail "Edit on it: its card, and saved"
) || exit 1
ok "an event clicked: shown on a card of its own; Edit opens its card to change it"

# the next event, shared with the other Cabby apps (Cabpatch Home's clock)
NEXT=$(cat "$XDG_DATA_HOME/cabby/shared/cablife/next" 2>/dev/null)
[ "$NEXT" = "Tomorrow 4pm · Lesson with Ada" ] || fail "the next event shared: '$NEXT'"
ok "the next event, shared for Cabpatch Home"

# a new event on its card (n): its title; its start on wheels (Ctrl+D):
# three days on (Down, thrice), 7 (Right past the month and year to the
# hour, Up twice from 9), pm (Right twice, Down), Enter; its end an hour after; Enter saves
PICK7PM="key right; key right; key right; key up; key up; key right; key right; key down;"
run "key n; wait 50; $(keys 'Choir') key ctrl+d; wait 50; key down; key down; key down; $PICK7PM $(shot picker) key enter; wait 50; $(shot card) key enter; wait 100; $(shot saved)"
grep -q "^saved Choir $(date -d '+3 days' +%Y-%m-%d) 19:00" "$WORK/out" || fail "the card: Choir, in three days at 7pm, saved"
grep -q "^start $(date -d '+3 days' +%Y-%m-%d) 1140 end $(date -d '+3 days' +%Y-%m-%d) 1200" "$WORK/out" || fail "its end, an hour after its start"
grep -q '"title":"Choir"' "$EVENTS" || fail "Choir kept"
ok "a new event on its card: what, and its start on wheels (its end an hour on), saved"

# over two days: its end (Ctrl+E) a day later; and the days it's on, each
# its own part: from its time on the first, until its time on the last.
# It clashes with tomorrow's lesson at 4pm: said on the card, at the first
# Save; saved at the second
run "key n; wait 50; $(keys 'Camp') key ctrl+d; wait 50; key down; key enter; wait 50; key ctrl+e; wait 50; key down; key enter; wait 50; key enter; wait 100; $(shot clash) key enter; wait 100; key w; wait 50; $(shot two-days)"
grep -q "^clash Lesson with Ada ($(date -d '+1 day' '+%a %-d %b'), 4pm)" "$WORK/out" || fail "a clash said: Camp, over tomorrow's lesson ($(grep clash "$WORK/out"))"
grep -q "^saved Camp $(date -d '+1 day' +%Y-%m-%d) 09:00" "$WORK/out" || fail "over two days: Camp saved"
grep -q '"title":"Camp".*"long":2' "$EVENTS" || fail "over two days: kept as two ($(grep Camp "$EVENTS"))"
ok "an event over two days: from its start on the first, until its end on the last; its clash said, then saved anyway"

# menus that pop up: Repeats (at 440,250 on the card), Weekly (its fourth)
run "key n; wait 50; $(keys 'Piano') press 1 470 357; wait 50; $(shot repeats-menu) press 1 500 515; wait 50; $(shot repeats-chosen) key enter; wait 100"
grep -q '^chose repeats 3$' "$WORK/out" || fail "the Repeats menu: Weekly chosen"
grep -q '"title":"Piano".*"repeats":"weekly"' "$EVENTS" || fail "Piano kept as weekly"
ok "a menu that pops up for Repeats, its choice kept"

# repeats until a day: Weekly, then Until a day (a month on), its last day
# on the wheels (a week later), kept; Forever is none
run "key n; wait 50; $(keys 'Scales') press 1 470 357; wait 50; press 1 500 515; wait 50; press 1 446 431; wait 50; press 1 575 486; wait 50; $(shot until-wheels) key down; key down; key down; key down; key down; key down; key down; key enter; wait 50; $(shot until-card) key enter; wait 100; key enter; wait 100"
grep -q "^until $(date -d '+30 days' +%Y-%m-%d)$" "$WORK/out" || fail "Until a day: a month on, to begin with"
grep -q '"title":"Scales".*"repeats":"weekly","until":"'"$(date -d '+37 days' +%Y-%m-%d)"'"' "$EVENTS" || fail "Scales kept weekly until a week after that ($(grep -o '"title":"Scales"[^}]*' "$EVENTS"))"
ok "repeats until a day: Until chosen, its last day on the wheels, kept"

# Special day, chosen on a timed event's card: its day alone (no time on
# its wheels); the month and the year each a wheel of their own (a month
# on, a year on: Right, Down; Right, Down)
run "key n; wait 50; $(keys 'Birthday') press 1 340 357; wait 50; press 1 500 446; wait 50; press 1 575 179; wait 50; key right; key down; key right; key down; $(shot special-wheels) key enter; wait 50; key enter; wait 100"
ON=$(python3 -c 'import datetime, calendar
t = datetime.date.today(); m = t.month % 12 + 1; y = t.year + 1 + (1 if t.month == 12 else 0)
print(datetime.date(y, m, min(t.day, calendar.monthrange(y, m)[1])))')
grep -q "^start $ON -1 end $ON -1$" "$WORK/out" || fail "Special day: its day alone, a month and a year on ($(grep '^start' "$WORK/out"))"
grep -q '"title":"Birthday","day":"'"$ON"'","starts":"","ends":""' "$EVENTS" || fail "Birthday kept with no time ($(grep -o '"title":"Birthday"[^}]*' "$EVENTS"))"
ok "Special day: its day alone, no time; the month's and the year's own wheels"

# a color of its own (the card scrolled to Color: its second, green);
# kept, and it's what it's drawn in
run "key n; wait 50; $(keys 'Theory') pan 1 0 -400; wait 50; $(shot color-card) press 1 479 506; wait 50; key enter; wait 100; key enter; wait 100"
grep -q '^color #a6e3a1$' "$WORK/out" || fail "a color of its own: green chosen ($(grep -E '^(zone|color)' "$WORK/out" | tail -3))"
grep -q '"title":"Theory".*"color":"#a6e3a1"' "$EVENTS" || fail "its color kept ($(grep -o '"title":"Theory"[^}]*' "$EVENTS"))"
ok "an event's own color, chosen on its card and kept"

# a special day (What it is: Special day): the whole day, every year, red
run "key n; wait 50; $(keys 'Ada birthday') press 1 337 357; wait 50; press 1 700 430; wait 50; $(shot special-card) key enter; wait 100; $(shot special)"
grep -q '^chose kind 1$' "$WORK/out" || fail "What it is: a special day chosen"
grep -q '"title":"Ada birthday".*"repeats":"yearly"' "$EVENTS" || fail "a special day kept, every year"
grep -q '"title":"Ada birthday".*"kind":"day"' "$EVENTS" || fail "a special day kept as one"
ok "a special day: the whole day, every year"

# all day: its switch (its times, and its end, taken away)
# (the whole day's in the way of Piano at 9: said, then saved anyway)
run "key n; wait 50; $(keys 'Recital') press 1 783 172; wait 50; $(shot allday-card) key enter; wait 100; key enter; wait 100"
grep -q '^clash Piano ' "$WORK/out" || fail "All day: its clash with Piano said"
grep -q '^saved Recital [0-9-]* *$' "$WORK/out" || fail "All day: Recital saved with no time"
ok "all day: a switch on the card"

# people: Manage (at the side), your name typed, kept
run "press 1 196 489; wait 50; key ctrl+a; $(keys 'Thomas') $(shot people) key enter; wait 100"
grep -q '"name":"Thomas"' "$XDG_DATA_HOME/cablife/people.json" || fail "your name kept ($(cat "$XDG_DATA_HOME/cablife/people.json" 2>/dev/null))"
ok "people: your name, kept"

# a household of two (Harmony added to people.json): a visit over five
# whole days, in the background (What it is: its third), for you both
# (Whose: Harmony tapped on): saved at the first Save, clashing with
# nothing (tomorrow's lesson is in its days)
# (sed to a new file, not sed -i: a Mac's sed takes -i differently)
sed 's/]$/,{"id":"h-harmony","name":"Harmony","color":"#f5c2e7","changed":1}]/' "$XDG_DATA_HOME/cablife/people.json" >"$WORK/people.json"
mv "$WORK/people.json" "$XDG_DATA_HOME/cablife/people.json"
run "key n; wait 50; $(keys 'Mum and Dad here') press 1 783 172; wait 50; key ctrl+e; wait 50; key down; key down; key down; key down; key enter; wait 50; press 1 337 357; wait 50; $(shot background-menu) press 1 600 486; wait 50; press 1 505 565; wait 50; $(shot background-card) key enter; wait 100; $(shot background)"
grep -q '^chose kind 2$' "$WORK/out" || fail "What it is: in the background chosen"
grep -q '^clash' "$WORK/out" && fail "in the background: nothing clashes with it"
grep -q '"title":"Mum and Dad here".*"long":5' "$EVENTS" || fail "the visit kept over five days ($(grep 'Mum and Dad' "$EVENTS"))"
grep -q '"title":"Mum and Dad here".*"kind":"free"' "$EVENTS" || fail "the visit kept in the background"
grep -q '"title":"Mum and Dad here".*"person":"[^",]*,h-harmony"' "$EVENTS" || fail "the visit kept as you both's ($(grep -o '"person":"[^"]*"' "$EVENTS" | tail -1))"
ok "in the background: five days, for you both, in nobody's way"

# an alarm (the card's Alarm switch): kept for the desktop's ringer, at
# its reminder's time; and one ringing (as a phone's app is opened by one):
# Snooze sets it again, five minutes on. (It's in Camp's time: saved at
# the second Save)
run "key n; wait 50; $(keys 'Practice') key ctrl+d; wait 50; key down; $PICK7PM key enter; wait 50; press 1 311 400; wait 50; $(shot alarm-card) key enter; wait 100; key enter; wait 100"
ALARM=$(grep -l '^title Practice' "$XDG_DATA_HOME"/alarms/cablife-*.alarm 2>/dev/null | head -1)
[ -n "$ALARM" ] || fail "an alarm: kept for the desktop's ringer ($(ls "$XDG_DATA_HOME/alarms" 2>&1))"
Id=$(sed -n 's/^id //p' "$ALARM")
(CABLIFE_TEST_RINGING="$Id" run "wait 50; $(shot ringing) press 1 600 470; wait 50") || exit 1
grep -q "^alarm $Id Practice" "$WORK/out" && grep -q "^alarm snoozed$" "$WORK/out" || fail "an alarm ringing: its card, and Snooze"
ls "$XDG_DATA_HOME"/alarms/ | grep -q '_snooze' || fail "snoozed: set again ($(ls "$XDG_DATA_HOME/alarms"))"
ok "an alarm: set for its reminder's time, rung (as on a phone), snoozed"

# on a phone, the week: its > (an hour scrolled above the grid took its
# click), and the menu; a finger drawn up the month, the next month
(CABBY_GUI_PHONE=412x860 run "key w; wait 50; pan 1 0 -300; wait 50; press 1 150 26; wait 50; press 1 360 26; wait 50; key escape; key t; key m; wait 50; pan 1 0 -200; wait 50") || exit 1
grep -q '^zone forward$' "$WORK/out" && grep -q '^showing ' "$WORK/out" || fail "on a phone: the week's >, the next three days ($(grep -E 'zone|showing' "$WORK/out" | head -5))"
grep -q '^zone menu$' "$WORK/out" || fail "on a phone: the week's menu"
grep -q "^showing $(date -d "$(date +%Y-%m-15) +1 month" +%B) " "$WORK/out" || fail "on a phone: a finger drawn up the month: the next"
ok "on a phone: the week's > and menu (with its hours scrolled), and a swipe to the next month"

# on a phone with its keyboard up (the window shorter, 412 by 520): the
# card's middle scrolls (a finger drawn up it), the field typed in comes
# into sight above the keyboard (Notes, by Tab), and Save stays at its foot
(CABBY_GUI_PHONE=412x520 run "press 1 356 464; wait 80; $(keys 'Gig') pan 1 0 -300; wait 50; $(shot phone-scrolled) key tab; key tab; $(keys 'bring the amp') wait 50; $(shot phone-notes) press 1 340 465; wait 100; $(shot phone-clash) press 1 340 465; wait 100") || exit 1
grep -q '^saved Gig ' "$WORK/out" || fail "on a phone, with its keyboard: Save at the card's foot ($(grep -E '^zone|^saved' "$WORK/out" | tail -4))"
grep -q '"title":"Gig".*"notes":"bring the amp"' "$EVENTS" || fail "on a phone, with its keyboard: Notes typed in, scrolled to"
ok "on a phone, with its keyboard up: the card scrolls, the field typed in in sight, Save at its foot"

# the views: week, agenda, month
# on a phone (a pretend one: CABBY_GUI_PHONE): no side, the week as three
# days, and a round + for a new event, at the foot (412 by 860: its middle
# at 356, 804), its card fitting the screen
(CABBY_GUI_PHONE=412x860 run "$(shot phone-month) key w; wait 50; $(shot phone-week) key g; wait 50; $(shot phone-agenda) press 1 356 804; wait 50; $(keys 'Lunch') $(shot phone-card) key enter; wait 100; key enter; wait 100; press 1 360 26; wait 50; $(shot phone-menu) press 1 300 72; wait 50; $(shot phone-people)") || exit 1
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
		Key=$(cabby "$WORK/key.cby")
		echo "$Token $Key" >"$WORK/$Who.account"
		in_home "$WORK/$Who" cabby "$HERE/seed_sync.cby" "http://localhost:$PORT" "$Token" "$Key" || fail "seeding $Who's sync"
	done
	life_in() { Who=$1; shift; CABBY_GUI_SCRIPT="wait 200; $1 close" in_home "$WORK/$Who" timeout 90 "$LIFE" >"$WORK/out" 2>&1 || fail "the window, $Who's: $1"; }
	# Thomas: his name, then an invitation (Manage, Invite someone)
	life_in thomas "wait 2100; pause 2000; wait 100; press 1 196 489; wait 50; key ctrl+a; $(keys 'Thomas') press 1 370 445; pause 2500; wait 100; $(shot invited) key escape; wait 50;"
	cp "$WORK/out" "$WORK/invite.out"
	Code=$(sed -n 's/^household invite \([A-Z0-9-]*\)$/\1/p' "$WORK/out")
	[ -n "$Code" ] || fail "an invitation made: its code"
	# his wife: her name, the code typed, Join
	life_in wife "wait 2100; pause 2000; wait 100; press 1 196 489; wait 50; key ctrl+a; $(keys 'Ada') press 1 488 522; wait 50; $(keys "$Code") press 1 729 522; pause 2500; wait 100; $(shot joined) key escape; pause 2500; wait 100;"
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
	# her second computer (her Mac): her account, never invited. It's her,
	# in the household, as her account says: no second of her
	mkdir -p "$WORK/wifemac"
	read -r Token Key <"$WORK/wife.account"
	in_home "$WORK/wifemac" cabby "$HERE/seed_sync.cby" "http://localhost:$PORT" "$Token" "$Key" || fail "seeding her second computer's sync"
	life_in wifemac "wait 2100; pause 3000; wait 100; pause 2500; wait 100;"
	cp "$WORK/out" "$WORK/wifemac.out"
	MAC="$WORK/wifemac/.local/share/cablife"
	grep -q '^me: as the account has it$' "$WORK/wifemac.out" || fail "her second computer: her, as her account has her ($(cat "$WORK/wifemac.out" | grep -v '^shown' | head -8))"
	grep -q '^household: as the account has it$' "$WORK/wifemac.out" || fail "her second computer: in the household, as her account is"
	[ "$(sed -n 's/^me //p' "$WORK/wifemac/.config/cablife/settings")" = "$(sed -n 's/^me //p' "$WORK/wife/.config/cablife/settings")" ] || fail "her second computer: the same person as her first"
	grep -q '"title":"Family dinner"' "$MAC/events.json" || fail "her second computer: the household's events"
	[ "$(grep -o '{[^}]*}' "$MAC/people.json" | grep -vc '"gone":true')" = 2 ] || fail "her second computer: two people, Thomas and her, no second her ($(cat "$MAC/people.json"))"
	grep -q '"name":"Ada"' "$MAC/people.json" || fail "her second computer: her, by her name"
	ok "her second computer, never invited: her, in the household, no second her"
	# her account taken out of the household on the server (as when it's
	# left on another computer of an older CabLife, or it's another
	# household): not in it here any more, said, and joining again
	# offered; her second computer leaves it too, as her account says
	read -r Token Key <"$WORK/wife.account"
	Hers=$(printf '%s' "$Token" | sha256sum | cut -d' ' -f1)
	for M in "$S"/households/*/members; do
		grep -v "^$Hers$" "$M" >"$M.new"; mv "$M.new" "$M"
	done
	life_in wife "wait 2100; pause 3000; wait 100; pause 2500; wait 100;"
	grep -q '^household: not a member any more$' "$WORK/out" || fail "her account out of the household: said ($(grep -E '^(synced|household|sync)' "$WORK/out" | head -5))"
	grep -q '^household ' "$WORK/wife/.config/cablife/settings" && fail "her account out of the household: not in it here any more"
	grep -q '^synced ok$' "$WORK/out" || fail "her account out of the household: her own still synced ($(grep '^synced' "$WORK/out"))"
	life_in wifemac "wait 2100; pause 3000; wait 100;"
	grep -q '^household ' "$WORK/wifemac/.config/cablife/settings" && fail "her second computer: out of the household too, as her account says"
	ok "her account out of the household: said, not in it here, her second computer too; her own still synced"
else
	echo "(a household skipped: it needs CABWEB_SYNC, cabweb-sync, and a gnome-keyring that starts here)"
fi
echo "all passed"
