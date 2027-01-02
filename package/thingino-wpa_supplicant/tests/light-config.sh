#!/bin/sh
# The light build must take the configuration that /sbin/wlan writes and the
# options of S38wpa_supplicant.
# Usage: package/thingino-wpa_supplicant/tests/light-config.sh

set -e
cd "$(dirname "$0")/../../.."
light=package/thingino-wpa_supplicant/wpa_supplicant-light.config
rc=0

fail() {
	echo "FAIL: $*"
	rc=1
}

if grep -q '^update_config=' package/wifi/files/wlan.in &&
	grep -q '^CONFIG_NO_CONFIG_WRITE=y' "$light"; then
	fail "update_config is refused with CONFIG_NO_CONFIG_WRITE"
fi
if grep -q 'bgscan=.*simple' package/wifi/files/wlan.in &&
	! grep -q '^CONFIG_BGSCAN_SIMPLE=y' "$light"; then
	fail "bgscan simple is not built in"
fi
if grep -q '^CONFIG_NO_STDOUT_DEBUG=y' "$light" &&
	grep -qE 'DAEMON_ARGS.* -s ' package/wifi/files/S38wpa_supplicant.in; then
	fail "S38wpa_supplicant passes -s, the light build has none"
fi
if grep -q '^CONFIG_NO_STDOUT_DEBUG=y' "$light" &&
	grep -q 'DAEMON_ARGS -dd' package/wifi/files/S38wpa_supplicant.in &&
	! grep -q "grep -q '^ \*-d = '" package/wifi/files/S38wpa_supplicant.in; then
	fail "S38wpa_supplicant passes -dd unchecked, the light build has no -d"
fi

[ $rc = 0 ] && echo "light-config: ok"
exit $rc
