# Changelog

please refer to https://github.com/themactep/thingino-firmware/activity

## Unreleased

- kernel 7 / T31 sensors: every T31 sensor dtsi now claims the CIM MCLK pin
  (PA15, pinctrl group "cim-mclk", defined once in the thingino-t31 leaf DTS
  by kernel patch 0007) for the sensor node. Before, only the
  out-of-tree tx_isp_t31 module muxed PA15 to MCLK, so a built-in mainline
  sensor driver that probed before the module loaded (fw_devlink releases it
  at the 10 s deferred-probe timeout) got no clock and failed with -EIO
  (sc4336p "Error reading reg 0x3107: -5" on a Wuuk Y0510, Lu-Fi/openimp#1313).

- T41 / kernel 7: hardware video encoder. The AVPU driver
  (drivers/misc/avpu, kernel patch 0167) now also binds the T41's Allegro
  EL200 (`ingenic,t41-el200`: register window at 0x0, div_ispa as AHB1 gate,
  IVDC gate, vendor `clk_name`/`avpu_clk` parameters, JZ_CMD_FLUSH_CACHE
  syncs the user range); it builds as a module on the T41 and
  /etc/modules.d/10-avpu loads it, so /dev/avpu exists and OpenIMP can
  encode. Needs the T41 EL200 divider CE/busy fix (0166 of
  claude/k7-626-t41-cgu-ce, Lu-Fi/openimp#626) for the rate to latch.
  T31 behaviour is unchanged.

- thingino-button / kernel 3.10: a lost key release can no longer arm the
  20 s factory reset. XBurst1 GPIO both-edge emulation re-arms until the pin
  level is stable, gpio-keys re-checks a pressed key every 50 ms, and
  thingino-button drops holds the kernel no longer reports and measures
  holds with the monotonic clock. S15thingino-button records the real pid
  (`-s` instead of `-d`) and `stop`/`restart` no longer leave a daemon
  behind. See docs/thingino/reset-button.md.
