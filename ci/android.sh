#!/bin/bash
# CabLife on Android, in the emulator (CI's android job): installed and
# started, then an event added (n: a new one's card, its title typed, Enter); what it says (its test hook, CABLIFE_TELL) and its screen
# (as text, by Cabby's tests/android/look.py) shown in the log, and
# checked.
set -u
cd "$(dirname "$0")/.."
LOOK=${LOOK:-/opt/cabby/tests/android/look.py}
PKG=org.cabby.cablife
APK=cablife.apk
mkdir -p shots
adb wait-for-device
adb shell 'while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 1; done'
# (a busy emulator's "... isn't responding" dialogs, which take the taps: not shown)
adb shell settings put global hide_error_dialogs 1 2>/dev/null || true
adb install -r "$APK" || exit 1
sleep 15
START=(-n "$PKG/org.cabby.app.CabbyActivity" -e CABLIFE_TELL 1)
for try in 1 2; do
	adb logcat -c
	adb shell am start -W "${START[@]}"
	sleep 2
	pid=$(adb shell pidof "$PKG" | tr -d '\r')
	sleep 13
	adb shell pidof "$PKG" >/dev/null && break
	echo "(not running: started again; it was process ${pid:-none})"
	[ -n "$pid" ] && adb logcat -d --pid="$pid" | grep -v glBind | tail -60
	# (what Cabby said, and any crash: by tag, as the process may be gone)
	adb logcat -d -s cabby:V AndroidRuntime:E DEBUG:V libc:V SDL:V | tail -40
	adb logcat -d -b crash | tail -40
	adb shell am force-stop "$PKG"
done
# a new event: n (its card), its title typed, Enter
adb shell am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS >/dev/null 2>&1
adb shell input text n
sleep 2
adb shell input text Lunch
sleep 1
adb shell input keyevent KEYCODE_ENTER
sleep 3
adb exec-out screencap -p > shots/android.png
echo "--- CabLife on the screen"
python3 "$LOOK" shots/android.png || true
adb logcat -d > shots/android-logcat.txt
grep -E " cabby |$PKG| F DEBUG" shots/android-logcat.txt | grep -v "glBind\|uiautomator" | tail -40
fail=0
adb shell pidof "$PKG" >/dev/null && echo "ok: CabLife runs" || { echo "MISSING: CabLife isn't running"; fail=1; }
for want in "events [0-9]+" "saved Lunch"; do
	if grep -qE " cabby +: $want" shots/android-logcat.txt; then
		echo "ok: $want"
	else
		echo "MISSING: $want"; fail=1
	fi
done
exit $fail
