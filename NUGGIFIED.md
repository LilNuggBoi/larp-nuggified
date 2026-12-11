# larp-nuggified

An **unofficial** fork of [LarpCity](https://git.larpcity.xyz/larpcity/larp) that adds a few targeted
changes from other GPL-3.0 forks of the same compatibility layer. The goal is to fix the in-game audio
crackle seen on Linux/Proton (upstream reports
[#4068](https://git.larpcity.xyz/larpcity/larp/issues/4068),
[#5286](https://git.larpcity.xyz/larpcity/larp/issues/5286)) without taking on a whole other fork.

- **Base:** LarpCity `v1.3.1-linux-rc.4`, commit `8e011c6809c5e4c0c1b7277e6011064da3fc4e16`
  (branch `release/linux-v1.3.1`). The first commit of this repository is that tree, unchanged.
- **Changes:** one commit per port, listed in [CHANGELOG-NUGGIFIED.md](CHANGELOG-NUGGIFIED.md).
- **Status:** early testing on one Linux/AMD machine (Ryzen 5 7600, RX 7800 XT, GE-Proton11-16).

## Why

Stock LarpCity runs the console audio decoder (`xapu.dll`: Opus decode and sample-rate conversion)
synchronously on the title's own mixer thread (`apu.rs`: "We decode each command when it is queued").
On the console that work runs on separate audio hardware. On a PC under load the mix finishes late,
which is heard as crackle. MiniXS, bandaid (`LARP_APU_AHEAD`) and upstream PR
[#3858](https://git.larpcity.xyz/larpcity/larp/pulls/3858) all move it to worker threads.

## Switches added by this fork

| Variable | Default | Meaning |
| --- | --- | --- |
| `LARP_AUDIO_OFFLOAD` / `LARP_APU_ASYNC` | on | `0` = stock LarpCity behaviour (decode on the mixer thread) |
| `LARP_APU_THREADS` | `4` | Decoder worker threads, 1 to 16 |
| `LARP_DENORMALS` | off | `flush` = FTZ/DAZ on title threads. Opt-in: the console runs title code without it |

Check `play.log` for `audio decoder: Opus decoded on worker threads ... on=true` and
`title threads: denormal floats flushed ... flush=false|true`.

## Using a release

1. Install the official LarpCity **v1.3.1-linux-rc.4** package as usual.
2. Replace `Larp/bin/larp.exe` with the `larp.exe` from this repository's release, after checking its
   SHA-256 against the release notes. Keep the original to switch back.
3. Launch with `linux/run.sh` as usual. The shader cache of stock rc.4 stays valid (no shader changes).

## Building

The build is a Windows `larp.exe`, cross-compiled on Linux and run under Proton, as upstream's own.
See [`tools/nuggified/cross-build.sh`](tools/nuggified/cross-build.sh): Rust 1.98.1 (pinned in
`rust-toolchain.toml`) with the `x86_64-pc-windows-msvc` target, `clang-cl`, `lld-link`, `llvm-lib`,
and an MSVC sysroot (for example one made by `xwin`). Without `dxc`, the script seeds
`target/shader-replace/` from an official package's `bin/shader-replace/`.

## Credits

All code is GPL-3.0-or-later. Credit for the fixes belongs to:

- [LarpCity](https://git.larpcity.xyz/larpcity/larp) and its contributors: the base.
- [MiniXS](https://github.com/Androtim/MiniXS) by Androtim: the async `xapu` decoder and FTZ/DAZ code,
  ported from MiniXS branch `v2.1`.
- MiniVI Wave 8B and [ReVIctory](https://github.com/ReTerryDavis/ReVIctory) PR #37: origin of
  MiniXS's async decoder.
- [bandaid](https://github.com/dasidk/bandaid) by dasidk: the same approach, which pointed here.

This repository contains no game files, code or assets. It is not affiliated with or endorsed by the
game's developer or publisher, or by LarpCity.
