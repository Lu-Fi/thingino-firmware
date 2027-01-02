# Changelog

please refer to https://github.com/themactep/thingino-firmware/activity

## Unreleased

- kernel 7.3 / T10: the USB PHY is set up with the T10 sequence (16 bit, reset
  held 1 ms) and the controller core is reset after it, as in kernel 3.10.
  Before, it got the T20 sequence and the USB Wi-Fi could not answer
  (Lu-Fi/openimp#2791).

- kernel 7.3 / T-series: the system timers run at 1.5 MHz, so the delay loop is
  calibrated correctly. udelay() waited only 27 % of the time
  (Lu-Fi/openimp#2787).

- kernel 7.3 / T31: open-tx-isp and openimp from the same next as T10 and T20.

- kernel 7.3 / T10, T20: /dev/rmem is mapped cached and its flush ioctl works,
  as in kernel 3.10. The uncached mapping cost the encoder 10 to 16 ms per key
  frame, and the ISP dropped frames (24.5 instead of 25 fps with two streams
  on a Wyze Cam v2). rmem.cached=0 goes back. Other SoCs keep the uncached
  mapping. The heartbeat daemon of the web UI runs at nice 19, so its process
  bursts no longer cost frames (Lu-Fi/openimp#2785).

- kernel 7 / thingino-soc-vpu (T20, shared scheduler also used by T23): a
  kill -9 of a streaming encoder no longer leaves the process spinning in the
  kernel. The VPU job wait is killable and stops the core on a fatal signal,
  close releases by file instead of by thread, free-list nodes are never
  queued twice, user-supplied list pointers and the WOR_VPU_REG physical
  address are validated, and an error interrupt ends the job wait at once
  (same fixes as the kernel 3.10 patches 0097..0106 of the aperto branch; Lu-Fi/openimp#1947).
  Not run on a camera with kernel 7.3 yet.

- wifi: `power_off_wlan_pins` in S36wireless now drives each WLAN power pin
  to the inactive level of its last sequence step. Before, the loop split the
  "pin state" list word by word, so every pin (and GPIO 0 and 1) was set to
  1 and active-high modules were not powered off at boot or before a
  reboot (Lu-Fi/openimp#2783). New host test
  `package/wifi/tests/power-off-wlan-pins.sh`. wpa_supplicant 2.12 also gets
  the upstream hostap fix "Do not stall after a connection failure with
  multiple networks".

- fw_ota.sh: the SD card is probed with a real write + fsync before the
  firmware is staged on it, and a failed SD upload is retried once via
  /tmp. The staging logic is now `upload_firmware()` with a regression test
  (`scripts/test_fw_ota_staging.sh`).
- sysupgrade: the partial-download helpers (`get_image_offset`,
  `get_mtd_size`, `get_mtd_dev`) are defined before `handle_payload`, so
  `-r` and `-k` downloads no longer stop with "not found". `-b` downloads
  the whole boot partition of the camera and refuses a release with another
  boot size (the env partition is no longer overwritten by `-b`). A release
  that cannot be read gets its own message.
- rootfs: the NOR `fw_env.config` env size follows the U-Boot version
  (0x8000 for 2013.07, else 0x10000); stale files with tabs or a sector-size
  field are rewritten. On a camera with a 2026.x U-Boot the shipped size
  changes from 0x8000 to 0x10000; an env written with the old size is read
  as invalid until it is written again.

- thingino-core: a failing user `thingino.user.json` import now prints a
  build warning instead of vanishing (`jct` exits 0 on files it cannot
  parse, so an `Error:` on stderr counts as a failure). The build goes on.
- F01datetime keeps a clock that is already later than the build time (RTC
  or coprocessor) instead of resetting it to the build time.
- Makefile: the user `local.fragment` files are read before `thingino.mk`,
  so ISP module parameters (for example `isp_memopt` or the ISP clock)
  follow them.

- thingino-isp-guard: new optional package `BR2_PACKAGE_THINGINO_ISP_GUARD`
  (default off, needs the open ISP stack). `/etc/init.d/S10isp-guard` is a
  crash-loop guard: a boot that crashes or resets before it ran 300 s with
  the ISP in use makes the next boot skip the ISP and sensor modules and
  timps, so the camera stays reachable. U-Boot variable
  `isp_open=auto|manual|off`; `S10isp-guard clear` re-arms it. Planned
  reboots, flash-ota and a new firmware image do not count as crashes.
  Ported from the aperto branch.

- kernel 7 / T31 sensors: every T31 sensor dtsi now claims the CIM MCLK pin
  (PA15, pinctrl group "cim-mclk", defined once in the thingino-t31 leaf DTS
  by kernel patch 0007) for the sensor node. Before, only the
  out-of-tree tx_isp_t31 module muxed PA15 to MCLK, so a built-in mainline
  sensor driver that probed before the module loaded (fw_devlink releases it
  at the 10 s deferred-probe timeout) got no clock and failed with -EIO
  (sc4336p "Error reading reg 0x3107: -5" on a Wuuk Y0510, Lu-Fi/openimp#1313).
- wpa_supplicant: new light build option for 8 MB flash images,
  `BR2_PACKAGE_THINGINO_WPA_SUPPLICANT_LIGHT` (default off). It builds from a
  short feature list: nl80211 (+WEXT when a driver selects it), WPA2-PSK, AP
  mode for the setup portal, bgscan simple, the control interface; no P2P,
  WPS, autoscan or debug output. The backend is a choice:
  mbedtls (default, adds SAE/WPA3-Personal, OpenWrt hostapd mbedtls patches
  110-149 by Glenn Strauss, David Bauer and Karsten Sperling) or internal (WPA2-PSK only). libnl is trimmed to
  libnl-3 + libnl-genl-3 unless a target program links more. Builds without
  the option are unchanged. See docs/wifi/wpa-supplicant-light.md.

- thingino-button / kernel 3.10: a lost key release can no longer arm the
  20 s factory reset. XBurst1 GPIO both-edge emulation re-arms until the pin
  level is stable, gpio-keys re-checks a pressed key every 50 ms, and
  thingino-button drops holds the kernel no longer reports and measures
  holds with the monotonic clock. S15thingino-button records the real pid
  (`-s` instead of `-d`) and `stop`/`restart` no longer leave a daemon
  behind. See docs/thingino/reset-button.md.
