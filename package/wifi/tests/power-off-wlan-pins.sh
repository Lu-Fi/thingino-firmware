#!/bin/sh
# shellcheck disable=SC2034,SC2329 # wlan_pins_state and gpio are used by the sourced functions
# Host test for power_off_wlan_pins in S36wireless.in with a stub gpio.
# Usage: package/wifi/tests/power-off-wlan-pins.sh

here=$(cd "$(dirname "$0")" && pwd)
src="$here/../files/S36wireless.in"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail=0

# the two functions under test, cut out of the init script
sed -n '/^collect_wlan_sequence()/,/^}/p;/^power_off_wlan_pins()/,/^}/p' "$src" >"$work/funcs.sh"
[ -s "$work/funcs.sh" ] || {
	echo "FAIL: functions not found"
	exit 1
}

check() {
	name="$1"
	seq="$2"
	want="$3"
	: >"$work/log"
	gpio() { echo "$*" >>"$work/log"; }
	# shellcheck source=/dev/null
	. "$work/funcs.sh"
	wlan_pins_state=""
	collect_wlan_sequence "$seq"
	power_off_wlan_pins >/dev/null
	if [ "$(cat "$work/log")" = "$want" ]; then
		echo "PASS: $name"
	else
		echo "FAIL: $name"
		echo "  want: $(echo "$want" | tr '\n' ';')"
		echo "  got:  $(tr '\n' ';' <"$work/log")"
		fail=1
	fi
}

nl='
'
check "active-high pin (set 0, set 1): ends off" "18 set 0${nl}18 set 1" "set 18 1
set 18 0"
check "active-low pin (set 1, set 0): ends off" "18 set 1${nl}18 set 0" "set 18 0
set 18 1"
check "two pins, GPIO 0/1 untouched" "18 set 0${nl}18 set 1${nl}57 set 1" "set 18 1
set 18 0
set 57 0"
check "no sequence: nothing touched" "" ""

if grep -Eq '^set (0|1) ' "$work/log"; then
	echo "FAIL: GPIO 0 or 1 touched"
	fail=1
fi
exit $fail
