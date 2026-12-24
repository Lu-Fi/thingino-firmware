# Changelog

please refer to https://github.com/themactep/thingino-firmware/activity

## Unreleased (Lu-Fi fork)

- T23 kernel 4.4.94: the Helix bitstream wait (vpu_wait_bs_complete) fails
  the job with -1 after a timeout instead of resetting the core and waiting
  again for an interrupt the reset core never raises (soc/t23 patch 0004,
  Lu-Fi/openimp#1680, beyond vendor). A job that never completed kept the
  streamer in the kernel for good. Same as vpu_wait_complete() and the
  3.10.14 aperto patch 0102.
- T23/T32 kernel 4.4.94 and T32/T33 kernel 5.15.170: the ingenic_vpu
  (Helix/Radix) job waits and the channel/VPU request waits no longer
  restart on -ERESTARTSYS (soc/t23 patch 0003, soc/t32 patch 0005,
  5.15.170 patch 0011, Lu-Fi/openimp#1612). The vendor restarted an
  interruptible wait with a fresh timeout on every signal, so a killed
  streamer with a hung VPU job (or waiting for a busy channel/VPU) looped
  in the kernel for good. The waits are uninterruptible and bounded by
  the job's mdelay, as on T41 (#1278). The 3.10.14 soc_vpu has the
  equivalent fix on aperto (0097, 0102, 0103).
- T41 kernel: a hung Helix (JPEG, VPU1) job no longer kills the SoC
  (linux 4.4.94 soc/t41 patch 0003, Lu-Fi/openimp#1278, beyond vendor).
  A job that reads from the IVDC and never gets its picture left a bus
  read outstanding, and the vendor timeout branch then read Helix
  registers: watchdog reset. Now the warning is logged first, the IVDC
  VPU1 side is released, and Helix registers are read / the core is reset
  only after the CPM stop ack (IVDC block reset when the ack does not
  come). No ack at all (timeout, per-job reset or open): the core is
  marked wedged, its IRQ masked, no register touched; jobs and opens fail
  with -EIO until a reset gets the ack. After an IVDC timeout further IVDC
  jobs fail with -EIO until the next open. The job and VPU waits are
  uninterruptible and bounded (a signal no longer spins the vendor
  -ERESTARTSYS loop, so killing a streamer with a hung job works).
  CPM_SRBC: only the Helix bits change, no stale snapshot written back.
  Stale completions no longer finish the next job; vpu_reset waits for
  the ack with interrupts on (20 ms max); vpu_open no longer returns with
  vpu->slock held. Steps: `helix.ivdc_timeout_steps` (read-only).
- sc5336 (T41) sensor: deterministic chip-revision timing set at stream on
  (ingenic-sdk patch 0004). `sensor_s_stream` read 0x3040 right after stream on,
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
