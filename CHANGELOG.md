# Changelog

please refer to https://github.com/themactep/thingino-firmware/activity

## Unreleased

- k7 sensor DTS (configs/sensors t20/t23/t31/t41): the fixed sensor supplies (regulator-fixed without a driver, CONFIG_REGULATOR is
  off in the k7 configs) are disabled, so fw_devlink no longer holds the sensor probe until its 10 s deferred-probe
  timeout (Lu-Fi/openimp#1316). Compile-checked (Wuuk T31 DT); device proof owed.
- kernel 7 / T31 sensors: every T31 sensor dtsi now claims the CIM MCLK pin
  (PA15, pinctrl group "cim-mclk", defined once in the thingino-t31 leaf DTS
  by kernel patch 0007) for the sensor node. Before, only the
  out-of-tree tx_isp_t31 module muxed PA15 to MCLK, so a built-in mainline
  sensor driver that probed before the module loaded (fw_devlink releases it
  at the 10 s deferred-probe timeout) got no clock and failed with -EIO
  (sc4336p "Error reading reg 0x3107: -5" on a Wuuk Y0510, Lu-Fi/openimp#1313).

- thingino-button / kernel 3.10: a lost key release can no longer arm the
  20 s factory reset. XBurst1 GPIO both-edge emulation re-arms until the pin
  level is stable, gpio-keys re-checks a pressed key every 50 ms, and
  thingino-button drops holds the kernel no longer reports and measures
  holds with the monotonic clock. S15thingino-button records the real pid
  (`-s` instead of `-d`) and `stop`/`restart` no longer leave a daemon
  behind. See docs/thingino/reset-button.md.
