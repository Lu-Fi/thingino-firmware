# Changelog

please refer to https://github.com/themactep/thingino-firmware/activity

## Unreleased (Lu-Fi fork)

- Unlock-without-lock trap (Lu-Fi/openimp#1083, diagnostics only, never release images): kernel patch 0131 and option
  `BR2_THINGINO_DIAG_PTRAP`. The stock preempt_count arithmetic stays; a conditional trap in every unlock and checks
  around interrupt handlers, tasklets, timers, work, NAPI polls, RCU callbacks and ioctls record address, callers,
  count, task and time, plus the thread_info words next to the count. Output in the kernel log, `/proc/diag_ptrap` and
  the rstdiag record.
- Exit-in-interrupt diagnostics (Lu-Fi/openimp#1083, diagnostics only, never release images): kernel patch 0130 on top
  of 0119. With `BR2_THINGINO_DIAG_STACKGUARD` the task, the raw thread_info and the preempt count are printed before
  "Aiee, killing interrupt handler!", and a non-zero preempt count of a task interrupted in user mode panics at once
  with the interrupted epc.
- Dead-task diagnostics (Lu-Fi/openimp#1083, diagnostics only, never release images): kernel patch 0119 on top of
  0118. With `BR2_THINGINO_DIAG_STACKGUARD`: schedule() returning in a TASK_DEAD task in do_exit() (the 2026-12-12
  PC420 dead-task spin, silent with CONFIG_BUG=n), a TASK_DEAD task entering __schedule() with PREEMPT_ACTIVE, an
  impossible preempt_count (bits 26/27/29-31, hard-IRQ level) at __schedule() entry or at do_IRQ() entry (interrupted
  task, hard-IRQ nesting > 2, depth > 0x40), and do_exit() in atomic context now dump the task (state, exit_state,
  flags, on_rq, preempt_count, raw thread_info, canary, stack top) and panic from their own call sites. The jz_wdt
  pre-timeout prints a key line (task state, preempt_count, softirq pending, interrupted epc/ra/sp) before and after
  show_state(). New `BR2_THINGINO_DIAG_RSTDIAG` (kernel `JZ_DIAG_RSTDIAG`): the openimp tools/rstdiag record built in
  and armed at every boot, 44 KB window phys 0x5000 (T20/T21); `S02rstdiag` saves the previous record to
  /tmp/rstdiag-prev.bin and /etc/rstdiag-last.bin and logs a summary (tag rstdiag).
- Stack guard diagnostics (Lu-Fi/openimp#1083, diagnostics only, never release images): kernel patch 0118
  + `BR2_THINGINO_DIAG_STACKGUARD` (needs `BR2_THINGINO_DIAG_KDEBUG`, kernel 3.10). A bad preempt_count at
  softirq entry/exit ("huh, entered softirq ..."), after a hard IRQ handler, or an overwritten STACK_END_MAGIC
  now prints the raw thread_info, canary, stack_not_used, the lowest 64 stack words and the current task and
  panics (own call site per path, kept by the 0117 sled and rstdiag) instead of repairing the count.
  `/proc/diag_stackmin` shows the minimum free kernel stack (all threads, kernel threads, at hard-IRQ entry);
  `S41diag-sampler` logs its first line. jz_wdt pre-timeout: a >= 60 s watchdog whose userspace feeder is
  silent for timeout - 18 s dumps `show_state()` and panics before the hardware bite (sysupgrade's 30/10 s
  watchdog is not watched; `/sys/module/jz_wdt/parameters/diag_pretimeout` and `diag_pretimeout_margin`). RCU stall timeout 21 s.

- rootfs_script: a user overlay etc/hostname now only sets the rootfs /etc/hostname and /etc/hosts; os-release keeps
  the generated ing-<model> name, so S04hostname treats the overlay name as custom and no longer appends -xxxx
  (Lu-Fi/openimp#1571).
- thingino-uboot: the pre-patch hook that cleared .applied_patches_list (from 86faf4c4a) is removed again, the same
  change as the closed upstream #1947: after an interrupted post-patch hook the tree is already patched, so a retry
  re-applies onto it. Recovery stays `make rebuild-uboot`. thingino-uboot.mk now equals upstream aperto.
- aperto sync 2026-12-19: upstream aperto merged after our PRs went upstream (themactep #2641 #2642 #2645 #2646 #2647 #2648).
  The fork now takes the QC3 profile from configs/cameras-exp (upstream location; the configs/cameras copy is gone),
  upstream timps.mk/timps-motion (no send2train on aperto; the file only exists on ciao), the upstream battery webui
  and the shellcheck-clean diag scripts.
- openimp, open-tx-isp: pins bumped to the latest Lu-Fi next (openimp e1ce6c787, open-tx-isp 69ecd1fae; was aa42af3cd /
  5a6dcda92): T32/T33 face AWB on the live AWB and tuning getters before stream-on (Lu-Fi/openimp#1359, #1358), T40
  early tuning-set replay (#1360). Base of the T33L light-box image (Lu-Fi/openimp#230).
- openimp, open-tx-isp: pins bumped to the latest Lu-Fi next (openimp aa42af3cd, open-tx-isp 5a6dcda92; was faa3d1c85 /
  87d8dbcc5): T32 sensor fps word and anti-flicker on the live AE (Lu-Fi/openimp#1355), Helix ring zeroing (#1275).
  T41 kernel patch 0005 is present, as required for openimp >= 993834c23.
- T32 PRJ007: the gc4653 sensor module is built from open-tx-isp sensor-src/t32, and the T32 kernel keeps the vendor
  tx-isp-t32.ko thread_info layout (soc/t32 patch 0014; Lu-Fi/openimp#1314, #1336).

- openimp, open-tx-isp: pins bumped to the latest Lu-Fi next again (openimp faa3d1c85, open-tx-isp 87d8dbcc5; was 7a0af63a9 / 5b33c4950): T32 gamma_ev_* and awb_sat_weight switches.

- openimp, open-tx-isp: pins bumped to the latest Lu-Fi next (openimp 7a0af63a9, open-tx-isp 5b33c4950; was 911327592 / 9ea769f9d): T32 fixes (flip after restart #1317, gc4653 timing as the module vendor #1336, AE speed #1335, BCSH/CLM #1331/#1332, #1322/#1324/#1322 round 2 (MXU2), #1325/#1327/#1329). T41 kernel patch 0005 is present.

- T41 kernel (linux 4.4.94 soc/t41 patch 0005): Helix review rework, a hung core at open and signals no longer
  leave the SoC stuck, SRBC bits handled (Lu-Fi/openimp#1278; same code as the ciao PR rework 7104a601c).
- openimp, open-tx-isp: pins bumped to the latest Lu-Fi next (openimp 911327592, open-tx-isp 9ea769f9d; was d83d4adb6 /
  ea29fe5af). T41 kernel patch 0005 is present, as required for openimp >= 993834c23.

- fw_ota.sh: the SD card staging area is probed with a real write (touch + rm) instead of `test -w`, which busybox
  reports true for root on a read-only mount; a read-only card now falls back to /tmp staging (Lu-Fi/openimp#1267,
  themactep/thingino-firmware#2417).

- Eufy T8416 (T40XP): the unused RMII MAC node is disabled in the dts, so its pinctrl group no longer claims
  PB6/PB11/PB13 (ir850/ircut) and the vendor pinctrl-ingenic "gpio functions has redefinition" dump_stack is gone
  (Lu-Fi/openimp#242, #1255).

- T33 kernel: ipu v13 keeps the clock reference on a failed start (linux 3.10.14 soc/t33 patch 0011, same code and
  fix as soc/t32 0011; Lu-Fi/openimp#708, #1256).

- timps v1.13.5 and sync with upstream aperto (2026-12-08, themactep/thingino-firmware#2409: BR2_PACKAGE_TIMPS_ENV,
  ABUS fast-boot profile). The fork keeps its newer Lu-Fi next pins (openimp d83d4adb6, open-tx-isp ea29fe5af) and
  the T41 kernel patch 0005; base of the fleet images of Lu-Fi/openimp#1286.

- T41 kernel: a hung Helix (JPEG, VPU1) job no longer kills the SoC (linux 4.4.94 soc/t41 patch 0005,
  Lu-Fi/openimp#1278, beyond vendor). A job that reads from the IVDC and never gets its picture left a bus read
  outstanding, and the vendor timeout branch then read Helix registers: watchdog reset. Now the warning is logged
  first, the IVDC VPU1 side is released, and Helix registers are read / the core is reset only after the CPM stop ack
  (IVDC block reset when the ack does not come; no ack at all = core left alone, jobs fail with -EIO); after an IVDC
  timeout further IVDC jobs fail with -EIO until the next open. Stale
  completions no longer finish the next job; vpu_reset waits for the ack with interrupts on (20 ms max); vpu_open no
  longer returns with vpu->slock held. Steps: `helix.ivdc_timeout_steps`.
- Sync with upstream aperto (2026-12-07): ingenic-sdk patches renumbered to upstream's numbers, each applied once:
  0009 sc5336-t41 revision, 0010 t30-imx307 reset, 0011 oss2 device order (were fork 0013/0011/0012), fork-only
  0012 t33-build and 0013 t32-3.10-build (were 0009/0010). Fast-boot scripts take upstream's shellcheck notes; the
  ABUS fast profile keeps `csi_reset_us=1000` (fork open-tx-isp patch 0001).
- ABUS PPIC90520 fast boot after the upstream review (themactep/thingino-firmware#2378) and U-Boot t30-zrt-v3
  (gtxaspec/u-boot#3, pinned 0d2b9f30e): thingino-fastboot only for T30 + SPI NOR + timps, with a /proc/mtd layout
  check in fastinit/fastcfg; sysupgrade checks the fast ramdisk before flashing, keeps the streamer running for an SD
  download and cuts a downloaded tail instead of copying it; wakenotify never applies a stale lease after a cold boot;
  webhold refuses to relay when webui.auth_bypass_ips covers 127.0.0.1; uhttpd SO_REUSEPORT only with webhold; the
  Zeratul tag is built after U-Boot (env values); linux patch 0116 (mtdblock partition scan) dropped as a no-op.
  cam3: 20/20 cold starts, first JPEG 0.82-0.96 s after kernel start, clock, audio and chn0 after chn1 OK.
- wpa_supplicant 2.12: backport hostap e7ded383e "Do not stall after a connection failure with multiple networks"
  (package/all-patches/wpa_supplicant/2.12/0001). With two or more enabled networks a join failure right after a scan
  (e.g. the AP still holds the old station after `reboot -f`) left the station DISCONNECTED with no retry or rescan
  PC420 T21 proof: 30 reboots (20 `reboot -f`), 0 stalls, every boot associated at 14-19 s uptime (Lu-Fi/openimp#1249).
- sc5336 (T41) revision poll hardened after review (Lu-Fi/openimp#1195): ingenic-sdk patch 0009 now confirms 0x3040
  only with two equal consecutive valid reads, bounds the poll by real time (`rev_poll_ms`, jiffies, 0..100 ms,
  0 = one vendor read), keeps the confirmed revision per sensor instance (a confirmed 0x00 chip no longer waits or
  warns on every start), logs the last i2c error, retries a set write once and fails `s_stream` on a persistent
  i2c error (a read-back mismatch is only logged, as streaming on is what the vendor does). Host test
  `package/ingenic-sdk/tests/sc5336-t41-revision.sh` (pinned source + patch, 0x00 chip, permanent read-back
  failure, s_stream on/off branches).
- sc5336 (T41) sensor: deterministic chip-revision timing set at stream on (Lu-Fi/openimp#1195, beyond vendor,
  user-approved 2026-12-06): ingenic-sdk patch 0009. The vendor `sensor_s_stream` reads 0x3040 right after the init
  table (ends with stream on) without delay or return check; 0x3040 reads 0x00 or 0x03 by chance and the first
  write of the set can be lost, so 0x3258 (0x0c/0x08) and the first output row (4 sensor rows) changed between
  streamer restarts. Now 0x3040 is polled each start until valid (`rev_poll_ms`, default 20 x ~1 ms), cached as
  fallback, and the set is written with read-back. Proof on the T41NQ sc5336 cam: 10/10 starts (5 with module
  reload, 5 streamer restarts) 0x3258=0x08 0x3249=0x07 0x3934-7=0x05/0x07/0x74, picture offset +2.64..+2.73 px
  vs a fixed reference (installed module: 0x0c/0x08 mixed, 0 or +2.7 px).
- openimp pinned to Lu-Fi next 74241c68f (make check green; t31/t40 encoder EP3 HWRC rebuild #604) and open-tx-isp to
  next 6bdd227ac (OIMP Plus review 2: ae_speed set 1 rise boost cap / hunting guard / reload race fixes, #1166 no
  __udivdi3 in the T31 module, dn_vis snapshot, default-off review items). T31 box proof of set 1 vs the vendor
  (openimp #1155/#1156): faster settle on every step, no overshoot, no low-light pumping. Image for the T31 soak (.21).
- Panic caller in the T21/T20 reset-PC sled (Lu-Fi/openimp#1083): kernel patch 0117. `panic()` hands its
  return address to the diag code; for a direct panic (no oops / hung task / lockup record before it) with a
  call site in kernel text the T21/T20 sled uses the free Q bit 17: `(call site - _text) >> 5`, 16-byte steps,
  so the reset records the 32-byte bucket of the `jal panic` (comm is not stored then; module panics keep the
  reason/comm form). `/proc/diag_lastpanic` prints `sled class=other reason=panic caller=0x...-0x... text_off=0x...`;
  map it with the System.map of the image (no KALLSYMS), e.g. openimp `tools/sled_decode.py --map`. Proof on
  the PC420 T21 (.24, 2026-12-05): `echo panic > /proc/diag_lastpanic` -> `RESET ERROR PC:A1A01A50` ->
  caller 0x800134a0-0x800134bf = `diag_write+0x128` (the jal at 0x800134b0). T23 and T20 kernel objects
  compile-checked. `S02resetcause` logs a non-writable RTC (`record none (rtc not writable ...)`) as
  `NORECORD ... rtc=not-writable` instead of `PANIC reason=  up=`, and keeps sled-only death records in
  /opt/diag-lastreset; host test `package/thingino-kopt/tests/resetcause-summary.sh` (also run under busybox).
- Reset cause after a power cycle (Lu-Fi/openimp#1168): `S02resetcause` no longer decodes the RTC
  word when the CPM RSR shows a power-on reset without the WDT bit (rsr=0x1). The cameras have no
  RTC backup supply, so RTCSAR (and ErrorEPC) hold power-on garbage; on the Wuuk T31X it reads
  `0x?bd25e8?`, which the decoder reported as `oops_in_irq epc=0xc1497a10`, `lockup` or `reboot`.
  Such boots now log `POWERON ... record lost` and are not copied to /opt/diag-lastreset.
  Host check: `sh package/thingino-kopt/tests/resetcause-summary.sh`.
- open-tx-isp pinned to Lu-Fi next 419f149ce (openimp #1154): the T31 module now defaults to
  `isp_memopt=0` like the stock tx-isp-t31.ko. No board change needed: 64 MB T31 boards (T31L,
  T31LC, T31N, T31ZL) already get `isp_memopt=1` on the generated `/etc/modules.d/20-isp` line
  (`BR2_ISP_MEMOPT_1` is the Config.soc.in default for `BR2_SOC_RAM_MB <= 64`, thingino.mk adds it
  as a fallback), as the vendor images do; 128 MB boards (T31X, T31A, T31AL) run 0 like the vendor.
  openimp pinned to next cedd384ff (docs/status only since d9ad8787a).
- Reset-PC sled on small-RAM boards (Lu-Fi/openimp#1145): kernel patch 0114. On the OKAM QC3
  (mem=25M) the class "other" sleds (reboot, restart, lockup without a location) lay above the
  Linux RAM, so the kernel took the stock restart and the reset left no cause. When the Linux RAM
  ends below 0x1c00000, "other" sleds use a compact layout (no uptime bucket, 16-byte steps,
  4-bit reason, two upper-case 6-bit comm chars) inside 0x1800000..0x188fff0; the layout follows
  mem= so the next boot decodes it the same way. 16-byte steps because ErrorEPC on the QC3 reads
  back the sled address + 8 (device: reboot and sysrq-b restart recognised).

- 32 MB low-memory boards keep the agent alive (Lu-Fi/openimp#1143): S95agent starts agentd at
  oom_score_adj 800, so with no WebUI request running the agent listener was the only
  low-memory-killer candidate and was killed for good (no respawn) on the OKAM QC3 at a short
  page-cache dip (cache 3564 kB vs limit 3584 kB during a day/night switch under soak load,
  188 kB freed). BR2_THINGINO_LOWMEM now keeps the agent daemons at 0 like uhttpd, and agentctl
  (the per-request shell adapter) raises itself to 800, so the killer drops a request, never the
  agent (target-finalize edit in thingino-kopt).
- T20 reset diagnostics (Lu-Fi/openimp#1142): kernel patch 0113 adds the diag-lastpanic restart
  hooks to soc-t20 jz_wdt_restart (identical to the T21 code hooked by 0112), and
  BR2_THINGINO_DIAG_LASTPANIC / BR2_THINGINO_DIAG_RESET_SLED are selectable for the T20 family.
  The unplanned Wyze v2 reset of #1142 left only "RESET ERROR PC:<__delay+4>"; with the record in
  RTC RTCSAR and the reset-PC sled the next one names its class and location. T20 uses the T21 sled
  layout (16-byte steps for class "other").

- ingenic-system-libs-neo: pin bumped to our fork aperto 5a8e95d (Lu-Fi/openimp#1003):
  SU_LED_Command only falls back to the sysfs GPIO <ledNum> flow on T40 (device-tree compatible
  "ingenic,t40"); on every other SoC a missing /proc/board/power/led<N> returns -1 without
  exporting or driving any GPIO, like the vendor libsysutils (T32 PRJ007, T33L checked on the
  device with an open-logging shim).

- Broken user config now warns in the build log (Lu-Fi/openimp#1101): `jct import` (thingino-jct
  v1.2.1, upstream design in src/json_parse.c parse_json_file) prints "Error: Failed to parse
  JSON" but merges an empty object and exits 0, so the `|| printf WARNING` in thingino-core.mk
  never fired. Both user-config paths (MMC image file, MTD user delta) now treat any "Error:" on
  the import's stderr as a failure and print the WARNING with jct's message. Host test: a hook
  harness with one valid and one '{bad' user json warns for the bad one only, in both paths.

- T32 PRJ007 Ethernet after a warm reboot (Lu-Fi/openimp#1071): kernel soc/t32 patch 0013
  pulses the PHY reset line PB26 (low 10 ms, 80 ms settle) in jz_mii_bus_probe before the GMAC
  DMA reset, like the vendor SDK 4.4 kernel on the same boards (mac0 ingenic,rst-gpio PB26
  active low, rst-ms 10). Without it the YT8512 kept its state over a warm reboot, gave no RMII
  REF_CLK, synopGMAC_reset timed out (DmaBusMode 0x00020101) and eth0 was missing. Device: the
  same pulse by hand (U-Boot `gpio clear/set 58`, or Linux gpio 58) brought the link back at
  100/full with a completing DMA reset.
- Config layer fork sync (Lu-Fi/openimp#1087): merged upstream aperto (thingino-config builds
  the runtime /etc/thingino.json view in /run and bind-mounts it over /etc). Before, the merged
  view was written into the overlayfs upper dir behind the live mount, so a `jct
  /etc/thingino.json set` stayed invisible through /etc until a reboot. Merge conflict in
  thingino-core.mk resolved by keeping the upstream MTD user-delta split and our build WARNING
  on a failed user-config import in both branches.

- SecuPlug SP1 T10L (jxh42) ispmem 8 -> 4 MiB (Lu-Fi/openimp#1096, beyond vendor, user OK
  2026-12-01): the T10 tuning node reserves vi_max_width x vi_max_height x 4 bytes each for
  temper (3DNR) and WDR. jxh42 reports vi_max 1280x720 (sensor driver common/sensor/t10/jxh42.c
  sets vi_max from its only window), so temper needs 3.52 MiB; the WDR half was never used: the
  sensor has no WDR mode, and neither timps nor OpenIMP (IMP_ISP_Tuning_SetWDRAttr, only the
  apitest calls it) enables WDR on T10. BR2_THINGINO_ISPMEM_MB=4 gives 4 MiB back to Linux
  (mem=42M -> 46M); WDR now answers -EPERM with the ispmem shortfall warning, as the vendor
  module does with 4 MiB. QEMU: boot, 3DNR (temper) buffer still allocated, stream, 0 oops.
  Device proof owed on .31 after the soak.

- T32 PRJ007 3.10.14 on aperto (Lu-Fi/openimp#1074): KERNEL_VERSION 3.10.14 on T32 now uses
  the vendor tree (thingino-linux T32-2.1.0-3.10.14, KERNEL_SOC t32) instead of the kernel.org
  tarball, which has no soc-PRJ007 and fell back to SOC_M200. Brought over from the
  t32-proofs1128 line: soc/t32 kernel patches 0001-0011 (toolchain fixes, overlayfs, GMAC
  50 MHz, YT8512 RMII, oss3 PRJ007 audio.ko, ipu v13 clock balance), the
  prj007_t32nq_gc4653_eth profile, audio/kopt wiring. timps stays on the aperto pin (v1.13.1),
  openimp.mk keeps the aperto T32/T33 rules. Verified: full PRJ007 build (CONFIG_SOC_PRJ007=y)
  and QEMU -M ingenic-t32 boot to login, tx_isp_t32 + audio loaded, timpsd started, 0 oops.

- T41 /proc/diag_lastpanic (Lu-Fi/openimp#1076): after a reset with only an alive word in
  RTCSAR, `wdt_starved` is now 1 (the word was already about a watchdog timeout old) or -1
  (unknown: the word landed earlier; on boards without a 32 kHz RTC crystal most alive writes
  fail, 1697 of 1781 on the Cinnado T41NQ, so the last landed word can be ~40 s older than the
  bite). It was 0 ("not starved") in that case, which is never right: a reset after an alive
  word is no clean restart. S02resetcause comment updated. Compile-checked (4.4.94 T41 build);
  device check with the next T41 image.

- ingenic-system-libs-neo: pin bumped to our fork aperto abc4450
  (Lu-Fi/openimp#909): SU_Key_EnableEvent/DisableEvent no longer report
  success for a disabled_keys store the kernel dropped (empty list is now
  written as "\n" instead of a zero-length write; a refused store re-reads
  the kernel state) and the key list is parsed as a bitmap list ("28-29").
  User decision 2026-12-01: use our fork, upstream neo PR 2 stays open.

- T21 reset diagnostics (Lu-Fi/openimp#1083): BR2_THINGINO_DIAG_LASTPANIC
  and BR2_THINGINO_DIAG_RESET_SLED are now selectable for the T21
  (kernel 3.10.14 patch 0112 adds the soc-t21 jz_wdt_restart hooks of
  0107/0108). The T21 soak resets of #1083 left only "CPU0 RESET ERROR
  PC:801A33A4" (= __delay inside jz_wdt_restart's mdelay(200), the PC of
  every kernel-initiated restart: panic, oops, hung task, reboot(2)), so
  the cause was lost. Diagnostics only, off by default.
- Fork sync 2026-11-30: merged upstream aperto 114549b7b (44 commits:
  thingino.json split into image config + user delta, firstboot backup
  wipe, raptor sync, wifi shared GMAC, merged rmem flush checks #2306/
  #2307/#2308). One copy per rmem patch kept (upstream's); fork-only
  kernel patches renumbered: 4.4.94 soc/t32 0003-mmc -> 0004-mmc,
  soc/t41 0003-diag-lastpanic -> 0004-diag-lastpanic.
- T33L (jzt33l_d61_t33l_cv2005_eth, Lu-Fi/openimp#925): the user overlay
  ships the vendor cv2005 sensor ko patched by open-tx-isp
  tools/patch_cv2005_again.py (again codes 0x0d-0x0f in SDK 2.1.0 order;
  README says how). Device sweep on the T33L: requests 1080/1084/1088
  (x1024) -> codes 0x0d/0x0e/0x0f patched, 0x0f/0x0d/0x0e vendor. Beyond
  vendor, user OK 2026-11-30.

- kernel 5.15.170 rmem (/dev/rmem flush ioctl, Lu-Fi/openimp#1010): the
  #996 range/direction check ported to the 5.15 driver from 0001
  (5.15.170/0010, mmap_read_lock variant): bad user address -EFAULT
  instead of an oops, unknown direction -EINVAL, len 0 no-op, flush
  clamped to the accessible mappings. Compile-checked only (no 5.15
  camera in the lab). Beyond vendor (the vendor driver oopses), user OK
  2026-11-30.
- A1 kernel rmem (/dev/rmem flush ioctl, Lu-Fi/openimp#1037): the A1
  driver turned the caller's physical address into a VA of the last rmem
  mmap of any process without a range check (oops on a bad address, BUG()
  on dir 3+ / len 0). thingino.mk sets KERNEL_SOC := a1 for the a1 git tree
  and soc/a1/0001 translates the address through the caller's own rmem
  mappings, clamps to the mapping, -EFAULT / -EINVAL otherwise. Valid
  vendor libimp flushes unchanged. Compile-checked only (no A1 camera). Beyond
  vendor (the vendor driver oopses), user OK 2026-11-30.
- T41 reset diagnostics (soc/t41/0003 + rcK, Lu-Fi/openimp#1038): a clean
  reboot now leaves its record (RESTART reason=reboot comm=rcK). Cause:
  on the Cinnado D1 T41NQ the RTC stops counting while the streamer is
  stopped (RTCSR frozen, WDT/TCU unaffected; measured with timps
  stop/start), and rcK stops timps first, so no RTC write could complete
  in the reboot notifier or jz_wdt_restart(). rcK now writes "reboot" to
  /proc/diag_lastpanic before it stops any service (other kernels ignore
  it). Every RTC write now runs the vendor sequence (rtc-ingenic.c
  ingenic_rtc_writel(): WRDY, unlock, WRDY, WEN, WRDY, write, WRDY) and
  never writes while WRDY is low; the #952 pre-armed WEN lost 2162 of
  6217 alive words in 19 h. reached_restart stays 0 on a plain reboot
  (the RTC is stopped by then); `reboot -f` keeps the kernel path.
- T32 kernel 3.10.14 (t32.generic.config, Lu-Fi/openimp#1025): enable
  CONFIG_JZ_AES and CONFIG_JZ_DES, so the image has /dev/aes and
  /dev/jz-des. soc/t32/0012 (applied where KERNEL_SOC is t32, i.e. the
  PRJ007 vendor tree T32-2.1.0-3.10.14) lets the drivers fall back to the PRJ007 clock names "gate_aes" /
  "gate_des" (clk.h CLK_NAME_AES/DES; the drivers asked for "aes"/"des",
  clk_get failed and the engine gate was never enabled). Beyond vendor:
  the OEM PRJ007 kernel has no AES/DES driver (the `jz-aes`/`jz-des`
  strings are only platform device names); user OK 2026-11-30. QEMU
  checked; the device test on the T32 is still owed.

- T41 kernel 4.4.94 reset diagnostics (BR2_THINGINO_DIAG_LASTPANIC,
  soc/t41/0003, Lu-Fi/openimp#952): the RTCSAR last-panic record now lands.
  Measured on the Cinnado D1 T41NQ: WEN clears after every RTC write, the
  first unlock after a reset takes tens of seconds and re-writing WENR
  restarts it, so the old in-path unlock never completed. A delayed work
  now unlocks early and keeps WEN armed; oops/panic write at once (one
  unlock request per second, 1.5 s budget, spinlock). While there is no
  death record an "alive" word every 10 s keeps the seconds since the last
  watchdog ping (ingenic_wdt_ping hook): a watchdog bite shows
  wdt_starved=1. CPU1's ErrorEPC is shown as errorepc1. Device proof:
  3/3 sysrq crashes -> reason=oops epc=sysrq_handle_crash+0x10, 3/3
  watchdog bites -> NORECORD + wdt_ping_age_s 55-57 wdt_starved=1, warm
  reboot OK. Open: a clean reboot leaves no reboot record (the restart-time
  write does not land; shows as NORECORD with a fresh watchdog ping). An
  RTC RAM channel (record, heartbeat, log tail) is in the code but off
  (diag_rtcram=1): a warm reboot with the RTC RAM switched on hung the
  board until a power cycle. S02resetcause logs alive/errorepc1.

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

## Unreleased

- sc5336 (T41) sensor: deterministic chip-revision timing set at stream on
  (ingenic-sdk patch 0009). `sensor_s_stream` read 0x3040 right after stream on,
  before the sensor answers reliably, so the revision-dependent timing set
  (0x3258/0x3249/0x3934/0x3935/0x3937) was chosen by chance and the picture
  started 4 sensor rows higher or lower between streamer restarts. The
  revision is now polled (two equal valid reads, `rev_poll_ms`, default 20 ms,
  0 = single vendor read), kept per sensor, and the set is written with
  read-back and one retry. Host test: package/ingenic-sdk/tests/sc5336-t41-revision.sh.
- T10-T31 kernel 3.10.14: a signal no longer ends a started IPU op (patch
  0126). The restarted ioctl wrote STOP and RESET into the running op, which
  hung a T31 camera until the watchdog reset it (Lu-Fi/openimp#2640).
- T21 kernel 3.10.14: the last-panic record works on boards without a 32 kHz
  crystal (patch 0127). The RTC clock comes from EXCLK there; before, no record
  was ever written on the PC420 (Lu-Fi/openimp#1083). The
  driver waits for the clock after the boot, not in it (Lu-Fi/openimp#2643).
- thingino-button / kernel 3.10: a lost key release can no longer arm the
  20 s factory reset. XBurst1 GPIO both-edge emulation re-arms until the pin
  level is stable, gpio-keys re-checks a pressed key every 50 ms, and
  thingino-button drops holds the kernel no longer reports and measures
  holds with the monotonic clock. S15thingino-button records the real pid
  (`-s` instead of `-d`) and `stop`/`restart` no longer leave a daemon
  behind. See docs/thingino/reset-button.md.
