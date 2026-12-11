#!/usr/bin/env bash
# Cross-build larp.exe (Windows PE, run under Proton) on Linux without cargo-xwin or dxc.
#
#   MSVC_SYSROOT=/path/to/msvc-sysroot SHADER_SEED=/path/to/Larp/bin/shader-replace \
#     tools/nuggified/cross-build.sh
#
# MSVC_SYSROOT  folder with VC/ and "Windows Kits/" (for example made by xwin); passed as /winsysroot.
# SHADER_SEED   an official package's bin/shader-replace/ (compiled replacement shaders). Copied into
#               target/shader-replace/ once and touched, so the build does not need dxc.
# Needs: rustup (toolchain from rust-toolchain.toml, target x86_64-pc-windows-msvc), clang-cl, lld-link, llvm-lib.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
: "${MSVC_SYSROOT:?set MSVC_SYSROOT to an MSVC sysroot (VC/ and Windows Kits/)}"
[[ -d "$MSVC_SYSROOT/VC" ]] || { echo "no VC/ under $MSVC_SYSROOT" >&2; exit 1; }
if [[ ! -e target/shader-replace/.seeded ]]; then
  : "${SHADER_SEED:?set SHADER_SEED to the bin/shader-replace/ folder of an official package (first build only)}"
  mkdir -p target/shader-replace
  cp -a "$SHADER_SEED"/. target/shader-replace/
  find target/shader-replace -type f -exec touch {} +
  touch target/shader-replace/.seeded
fi
if [[ -z "${DXC:-}" ]]; then
  # No dxc: keep the seeded outputs newer than their sources (a checkout or rebase touches the
  # sources). Only valid while this fork changes no shader source; set DXC to compile them for real.
  find target/shader-replace -type f -exec touch {} +
fi
export CARGO_BUILD_TARGET=x86_64-pc-windows-msvc
export CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_LINKER=lld-link
export CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_RUSTFLAGS="-C target-cpu=x86-64-v3 -Clink-arg=/winsysroot:$MSVC_SYSROOT"
export CC_x86_64_pc_windows_msvc=clang-cl CXX_x86_64_pc_windows_msvc=clang-cl AR_x86_64_pc_windows_msvc=llvm-lib
export CFLAGS_x86_64_pc_windows_msvc="--target=x86_64-pc-windows-msvc -Wno-unused-command-line-argument -fuse-ld=lld-link -winsysroot $MSVC_SYSROOT"
export CXXFLAGS_x86_64_pc_windows_msvc="$CFLAGS_x86_64_pc_windows_msvc"
export DXC="${DXC:-/nonexistent-dxc}"   # fail loudly if a shader would really need compiling
if [[ "${1:-}" == "test" ]]; then
  shift
  # Unit tests run under Wine: tools/nuggified/cross-build.sh test -p larp-hle --lib -- apu::
  export CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_RUNNER="${WINE:-wine}" WINEDEBUG="${WINEDEBUG:--all}"
  exec cargo test --locked "$@"
fi
cargo build --locked --profile release -p larp -j "${JOBS:-$(nproc)}"
sha256sum target/x86_64-pc-windows-msvc/release/larp.exe
