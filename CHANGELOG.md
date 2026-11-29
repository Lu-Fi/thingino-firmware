# Changelog

please refer to https://github.com/themactep/thingino-firmware/activity

## Unreleased (Lu-Fi fork)

- T41 kernel 4.4.94 reset diagnostics (BR2_THINGINO_DIAG_LASTPANIC,
  soc/t41/0003, Lu-Fi/openimp#952): the last-panic record now lives in the
  upper 2 KB of the RTC RAM (0x10004800), which takes plain stores once it
  is switched on (vendor rtc_ram_write_enable() bits), so the oops, panic
  and restart paths no longer depend on the RTC WENR/WRDY handshake that
  failed there. Record: reason, epc/ra/sp/badvaddr/cause, cpu, task, panic
  text, the kernel log tail at the oops/panic (/proc/diag_lastlog, kmsg_dump),
  a 1 Hz per-CPU heartbeat (interrupted pc/ra, task) and the last watchdog
  ping (ingenic_wdt_ping hook): a watchdog bite without a panic shows where
  the CPUs were and wdt_starved=1. RTCSAR stays the second channel; its
  write goes on after a WRDY timeout, checks the read-back and retries
  (measured on the Cinnado D1 T41NQ: WEN clears after every write, a write
  without it leaves WRDY low for > 2 s). S02resetcause logs the heartbeat
  on NORECORD and the log tail ("log ..." lines, kept in /opt/diag-lastreset).

- kernel rmem (/dev/rmem flush ioctl): the 3.10.14 range/direction check
  (0101) ported to the kernels that never got it: T33 vendor 3.10.14
  (soc/t33/0010) and 4.4.94 T32 / T31 / T23 (soc/t32/0004, soc/t31/0002,
  soc/t23/0002). A NULL or unmapped user address no longer oopses the
  kernel (T33L oops 2026-11-28 with the vendor libimp and
  IMP_Encoder_InputJpege(NULL), Lu-Fi/openimp#996): -EFAULT, unknown
  direction -EINVAL. Compile-checked (T33 on its own tree, the 4.4 copies
  against a 4.4.94 tree); device proof needs a new image.

- T33 (JZT33L profile): restored the PRJ008 kernel mapping (vendor tree
  T33-2.0.2.1-3.10.14 e10b0f77 + soc/t33 patches, KERNEL_SOC=t33) and the
  soc-PRJ008 include dir of open-tx-isp, both lost in the fork merge
  b9bf30b76; without them the T33 image built the vanilla 3.10.14 and
  failed (Lu-Fi/openimp#992). openimp on T32/T33 installs libimp only again
  (build-t32.sh / build-t33.sh build no openimp-tuningd; the target install
  failed on the missing daemon).

- kernel 4.4.94 T32 (sdhci-ingenic): the same leak as on T41 fixed
  (patch soc/t32/0003). sdhci_ingenic_set_clock() called devm_clk_get() on
  every clock change; the mux clock is already held from probe, so the lookup
  is dropped. Only compile-checked (no T32 4.4.94 image exists yet,
  Lu-Fi/openimp#953).

- kernel 4.4.94 T41: reset-surviving last-panic record (patch soc/t41/0003,
  kernel option JZ_DIAG_LASTPANIC). Oops, panic, hung task and restart reason,
  uptime bucket and epc/comm are kept in RTC RTCSAR and shown as
  /proc/diag_lastpanic after the next boot; jz_wdt_restart() commits the
  record. BR2_THINGINO_DIAG_RESETCAUSE and BR2_THINGINO_DIAG_LASTPANIC now
  also accept T41 on kernel 4.4.94 (S02resetcause logs the record to syslog).
  Off by default. RTCSAR channel only; build-checked, not yet measured on T41
  hardware (Lu-Fi/openimp#952).
- Cinnado D1 T41NQ: SD card detect on PB26 (active low, pull-up), the pin
  the stock firmware uses (kernel 3.10 jz_mmc0_pdata: cd_type GPIO,
  ext_cd_gpio 58). The family tree pin PB27 is not wired on this board, and
  the broken-cd polling used instead rescanned the empty slot every second:
  ~47 mmc0 IRQ/s, "Got command interrupt ... no command operation" about
  every 10 s and "error -22 whilst initialising SDIO/MMC card" (CMD5/CMD1
  answers from line noise) about every 45 s. With the GPIO the host stays
  idle until a card is inserted, like the vendor (Lu-Fi/openimp#951).

- kernel 4.4.94 T41 (sdhci-ingenic): the MSC mux clock is looked up once in
  probe instead of with a clk_get() on every clock change (patch
  soc/t41/0002). Each call left a 128 byte struct clk behind. A polled SD slot
  without a card (broken-cd, e.g. Cinnado D1 T41NQ) rescans every second and
  lost about 120 KB of kernel slab per minute, which ended in an OOM and a
  watchdog reset after about 4 h. Measured on the camera with a call counter:
  940 calls/min before and after, SUnreclaim +114 KB/min before, flat after.
  The vendor driver has the same leak (Lu-Fi/openimp#950, #949).

- libaudioprocess-neo: pinned to the Lu-Fi fork (branch aperto, 9f71acc). The
  WebRTC AEC no longer starts with the 12 ms far-end rewind of its startup
  phase; the Ingenic driver reference is already time-aligned. Before, about
  half of the AEC sessions on the T10 never locked (flat ~20 dB instead of
  33-41 dB echo reduction), on both the vendor and the open stack. Beyond
  vendor (Lu-Fi/openimp#640).
- kernel 3.10 IPU (jz_ipu_v13): hold the AHB1 clock gate during each op on
  every SoC that has one (T21/T30, T31 already did; patch 0011). Before, an
  OSD blend without an open encoder (first frame after idle) stalled until
  the 100 ms timeout. Beyond vendor (vendor enables AHB1 only on T31)
  (Lu-Fi/openimp#875).
- kernel 3.10 IPU patch 0011: the AHB1 hold is compiled out on T23 (the IPU sits on AHB0
  there and struct jz_ipu has no ahb1_gate member); the first version broke the T23 kernel build
  (Lu-Fi/openimp#901).
- kernel 3.10 IPU (jz_ipu_v13, all xburst1 SoCs): the wedge retry now
  re-programs the op after its stop/reset (patch 0010). Before, the retry
  fired an empty op, logged "recovered after reset+retry" and returned
  success although nothing was blended (Lu-Fi/openimp#875).
- thingino-button / kernel 3.10: a lost key release can no longer arm the
  20 s factory reset. XBurst1 GPIO both-edge emulation re-arms until the pin
  level is stable, gpio-keys re-checks a pressed key every 50 ms, and
  thingino-button drops holds the kernel no longer reports and measures
  holds with the monotonic clock. S15thingino-button records the real pid
  (`-s` instead of `-d`) and `stop`/`restart` no longer leave a daemon
  behind. See docs/thingino/reset-button.md.
