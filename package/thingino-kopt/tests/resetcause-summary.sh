#!/bin/sh
# Host check of the S02resetcause summary (openimp #1168): a power-on reset (rsr=0x1) must never
# decode the RTC power-on garbage as a record; a WDT restart (rsr=0x3) still decodes.
# Run: sh package/thingino-kopt/tests/resetcause-summary.sh
set -e
d=$(dirname "$0")
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
sed '/^case "\$1" in/,$d' "$d/../files/S02resetcause" > "$t/fn.sh"
. "$t/fn.sh"
# .21 Wuuk T31X power-on boot of 2026-12-03 13:17 (user power cycle after a hung sysrq-b)
cat > "$t/po" <<'X'
raw rtcsar=0x7bd25e84 rtccr=0x000000c5 rsr=0x00000001 errorepc=0xcb48eb1c c0_epc=0x00000000 c0_entrylo0=0x00000000 c0_entrylo1=0x00000000 c0_entryhi=0x00000000
record reason=oops_in_irq reached_restart=1 uptime=1h-6h cp0_ok=0
epc=0xc1497a10
epc 0xc1497a10
X
cat > "$t/rs" <<'X'
raw rtcsar=0x69736800 rtccr=0x000000c5 rsr=0x00000003 errorepc=0x801a1084 c0_epc=0x00000000 c0_entrylo0=0x00000000 c0_entrylo1=0x00000000 c0_entryhi=0x00000000
record reason=restart reached_restart=1 uptime=1m-10m cp0_ok=0
comm="sh"
X
fail=0
summary "$t/po" | grep -q '^POWERON rsr=0x00000001 .*rtcsar=0x7bd25e84' || { echo "FAIL poweron decoded: $(summary "$t/po")"; fail=1; }
summary "$t/rs" | grep -q '^RESTART reason=restart comm="sh"' || { echo "FAIL restart: $(summary "$t/rs")"; fail=1; }
[ $fail -eq 0 ] && echo "resetcause-summary: OK"
exit $fail
