# Changelog

please refer to https://github.com/themactep/thingino-firmware/activity

## Unreleased

- open-tx-isp: the T10 and T20 on kernel 7.x build the driver's native 7.x
  port (open-tx-isp 6c16c190, the T10 support added there by
  Lu-Fi/openimp#1616) against the SDK's 7.x tree; the patch sets
  package/open-tx-isp/t10-7.x and t20-7.x (made for the old pin 18601ae) are
  gone. The sensor stays the kernel's V4L2 driver and device tree.
- noname_t10l_jxh42_mt7601_k7: a profile timps.conf sets video0 to the
  JXH42's 1280x720. With timps' 1920x1080 default the main channel failed
  EnableChn on the 7.4 image (`/ch0` answered 503, only the sub stream ran).
  Lu-Fi/openimp#1606.
- Linux 7.4 mt7601u: the driver trusted a dongle whose MCU still ran the
  firmware of the previous boot (warm reset, USB power kept) and skipped the
  reset and upload; the probe then read garbage and Wi-Fi stayed down. The
  driver now resets a running MCU and uploads the firmware again
  (package/all-patches/linux/7.4). Lu-Fi/openimp#1608.
- Wi-Fi on 7.x: a USB radio (mt7601u) stays powered over a warm reset and
  could come back half-initialised (bad EEPROM version, BBP/RF reads fail),
  leaving the camera alive without network. S36wireless stop now unloads the
  driver of a USB radio on 7.x, and sysupgrade stage 2 de-authorises the USB
  dongle before its reboot. Lu-Fi/openimp#1608 (device proof pending).
- S03mac (Ingenic): a Wi-Fi-only board has no eth.mac, so S03mac ran on
  its first boot and replaced a wlan.mac from the user json layer with the
  serial-derived address (wlan0 came up on another MAC and got another DHCP
  lease). S03mac now keeps a wlan.mac that is already set and only derives
  one when it is missing. Lu-Fi/openimp#1607.
- U-Boot / kernel 7.x device trees: the DT injectors now read the profile
  thingino.json with the user layers (thingino.user.json) merged on top
  (scripts/board-json.py), like the image's /etc/thingino.json. Before, a
  user gpio override such as `gpio.mmc_cd: -1` reached the runtime config
  but not the U-Boot or kernel DT.
- open-tx-isp / kernel 7.x: the open camera stack (open-tx-isp + OpenIMP)
  now builds for the T10 on the mainline 7.4 kernel, on top of the T20 port:
  the T10 module builds the T20 sources with the T20 7.x platform layer
  (t10-7.x/), the bridge knows the JXH42 and the T10 DT nodes, and the
  kernel tree's V4L2 jxh42 driver supplies the sensor (kernel patch
  7.4/t10/0001 adds only thingino-t10-jxh42.dts, sensor on I2C0).

- wifi-mt7601u / kernel 7.x: MT7601U boards get Wi-Fi again on the mainline
  kernel. The vendor mt7601sta driver does not build on 7.x, so there the
  in-tree mac80211 driver `mt7601u` (nl80211, firmware
  mediatek/mt7601u.bin) is built and loaded instead; 3.10 keeps mt7601sta.
  The T10L JXH42 7.4 profile (noname_t10l_jxh42_mt7601_k7) has its MT7601U
  Wi-Fi back.
- open-tx-isp / kernel 7.x, T20: the V4L2 sensor bridge passed the ISP's
  gain register code to the mainline linear Q10 gain control, which clamped
  every request to 1x analogue gain; it now converts the code to Q10
  (t20-7.x/0004).

- wyze cam4: describe the red/blue status LEDs in the device tree so the
  stock `led` tool finds them, and drive the white flood enable (GPIO 47)
  with `gpio.white` (48) from `light`.

- sc5336 (T41) sensor: deterministic chip-revision timing set at stream on
  (ingenic-sdk patch 0011). `sensor_s_stream` read 0x3040 right after stream on,
  before the sensor answers reliably, so the revision-dependent timing set
  (0x3258/0x3249/0x3934/0x3935/0x3937) was chosen by chance and the picture
  started 4 sensor rows higher or lower between streamer restarts. The
  revision is now polled (two equal valid reads, `rev_poll_ms`, default 20 ms,
  0 = single vendor read), kept per sensor, and the set is written with
  read-back and one retry. Host test: package/ingenic-sdk/tests/sc5336-t41-revision.sh.
- thingino-button / kernel 3.10: a lost key release can no longer arm the
  20 s factory reset. XBurst1 GPIO both-edge emulation re-arms until the pin
  level is stable, gpio-keys re-checks a pressed key every 50 ms, and
  thingino-button drops holds the kernel no longer reports and measures
  holds with the monotonic clock. S15thingino-button records the real pid
  (`-s` instead of `-d`) and `stop`/`restart` no longer leave a daemon
  behind. See docs/thingino/reset-button.md.
