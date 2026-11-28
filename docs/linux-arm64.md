# Nihil on Linux on ARM64 — the port

## Since v4.17: -native-linux, no C library

On Linux on ARM64 (AWS Graviton and other ARM servers, a Raspberry Pi with a 64-bit system, Linux in a
container on a Mac), `nihil` compiles every program with `-native-linux`: the compiler writes the whole
program as ARM64 assembly for Linux (ELF), its runtime included, and `as` and `ld` (binutils) make it
into a **static executable with no C library**. Nothing to install but binutils; the executables need
nothing at all (a hello is about 40 KB, stripped).

It is the ARM64 backend of macOS (`src1/42_arm.nihil`, docs/macos-arm64.md), with three differences:

- **The text**: ELF's syntax (`X` / `:lo12:X` where Mach-O has `X@PAGE` / `X@PAGEOFF`, `.bss` for the
  globals, `_start` instead of `main`); C's variadic arguments stay in registers.
- **The layer of the system** (`src1/native_linux.nihil`, put after `src1/native.nihil` instead of
  `src1/native_mac.nihil`): the prelude speaks Linux's calls on x86-64; on ARM64 the kernel is the same
  (errno, flags and most layouts), but the numbers differ, only the `*at` calls take paths (open →
  openat, …), there is no fork, pipe or dup2 (clone, pipe2, dup3), struct stat is laid out differently
  (it is rewritten into x86-64's) and four flags of open have other bits.
- **The few C functions the runtime calls** (malloc, memcpy, write, mmap, fork, getenv … about 25):
  `src1/nhlibc.c`, written over Linux's calls with no C library, assembled for ARM64 Linux into
  `src1/nhlibc.s` (`make nhlibc`, with clang; the `.s` is kept in the repository, so a build needs no C
  compiler) and put at the end of every program. Where macOS and Linux give a number a different
  meaning (mmap's MAP_ANON, clock_gettime's clocks, getrusage's ru_maxrss), these functions keep
  macOS's, so the common part of the runtime is the same on both.

    linux-arm64/test.sh                  tests/ and tests/stage1/ this way (NIHIL_O0=1, NIHIL_GC_TORTURE=1)
    linux-arm64/ci.sh SEED.s             the compiler from another machine's text, its fixed point, the tests

## Bootstrapping

A Linux on ARM64 machine builds its first compiler from text another compiler wrote: any Nihil compiler
that knows `-native-linux` writes `src1/nihilc1.nihil` as ARM64 assembly for Linux, on any machine.
The checks (`tests.yml` and the release workflow) take the macOS job's compiler's text
(`build/linux-arm64/seed.s`, written by `macos/ci-native.sh`), assemble it on a GitHub ARM64 runner,
and check that the compiler it gives writes the same text, then that it compiles itself to the same text
again (fixed point), then run the tests as usual, without optimizations and with the collector under
pressure.

By hand, on a Mac and a Linux ARM64 machine (or a container: `colima start`):

    printf -- '-native-linux %s/src1/nihilc1.nihil\n' "$PWD" | build/macos/nihilc1-native > seed.s
    # on Linux on ARM64:
    bash linux-arm64/ci.sh seed.s

## Not yet

- `nihil profile` samples nothing here (Linux x86_64 only, as on macOS).
- The IDE's view of a program's assembly shows x86-64's disassembly.
- The page size is read from the kernel (AT_PAGESZ); the collector was measured with 4 KiB pages.
