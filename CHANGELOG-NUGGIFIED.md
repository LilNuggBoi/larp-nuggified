# Changelog (larp-nuggified)

Changes on top of LarpCity `v1.3.1-linux-rc.4` (`8e011c68`). Newest first.

## nuggified-0.1.0 — 2026-12-11

### Added
- **Opus decode and sample-rate conversion (`xapu`) on worker threads.** Port of MiniXS v2.1 `apu.rs`
  (async offload from MiniVI Wave 8B / ReVIctory #37). Stock LarpCity decoded every command
  synchronously on the title's mixer thread. On by default; `LARP_AUDIO_OFFLOAD=0` restores stock
  behaviour; `LARP_APU_THREADS` sets the worker count (default 4).
  Adapted for rc.4: exported `larp_loader::is_exiting()`; dropped MiniXS's `pipeline::exiting()` check;
  dropped the MMCSS "Pro Audio" call (Wine's `avrt.dll` is a stub). 13/13 `apu` unit tests pass under Wine.
- **FTZ/DAZ on title threads (opt-in).** Port of MiniXS v2.1 `placement.rs`: `title_thread()` and the
  title's `CreateThread` set MXCSR flush-to-zero and denormals-are-zero. Off by default because the
  console runs title code at MXCSR `0x1F80` (review of upstream PR #4630); `LARP_DENORMALS=flush`
  turns it on. Its unit test passes under Wine with the switch both off and on (the Win32 start-address
  check is skipped where Wine answers 0).

### Tested
- Linux, RX 7800 XT (RADV), Ryzen 5 7600, GE-Proton11-16, Series X profile, 30 fps cap, FG off.
  Car-and-crash stress test: crackle almost entirely gone; 10th-percentile fps 28.5 vs 25.7–27.5 on
  stock 1.2.6-rc.2 / 1.3.0. One short session; longer tests pending.

### Repository
- Removed LarpCity's GitHub workflows (mirrors to Codeberg/Radicle, issue triage, CI) and CODEOWNERS:
  they need LarpCity's secrets and maintainers. Builds are made with `tools/nuggified/cross-build.sh`.

### Known
- Under Wine, the decoder workers' `THREAD_PRIORITY_HIGHEST` maps to nice -3, below the title's
  threads (-11).
- Two `indirect execution: dropped` warnings at load, not seen in 1.3.0 or 1.2.6 logs; likely from
  rc.4's own GPU changes (unconfirmed).
