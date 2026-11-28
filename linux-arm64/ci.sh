#!/bin/bash
# linux-arm64/ci.sh SEED.s — the checks of Linux on ARM64 (-native-linux) for every push and pull request
# (.github/workflows/tests.yml), on Linux on ARM64: SEED.s is this checkout's compiler as ARM64 text for
# Linux, written by another machine's compiler (the macOS job's); assembled and linked with as and ld
# alone (no C library), it builds the compiler again, which must emit the same text (the other machine's
# and its own: a fixed point), then the test battery compiled by it: as usual, without optimizations,
# and with the collector under pressure (NIHIL_GC_TORTURE=1).
set -eu
cd "$(dirname "$0")/.."
fail() { echo "linux-arm64/ci.sh: $*" >&2; exit 1; }
[ $# -eq 1 ] && [ -f "$1" ] || fail "usage: linux-arm64/ci.sh SEED.s"
command -v as >/dev/null && command -v ld >/dev/null || fail "needs as and ld (binutils)"
make -s build/std_text.nihil build/prelude_text.nihil build/native_text.nihil
d=build/linux-arm64
mkdir -p $d
build() { as -o "$2.o" "$1" && ld -static -o "$2" "$2.o"; }
src="-native-linux $PWD/src1/nihilc1.nihil"
build "$1" $d/ci1
printf '%s\n' "$src" | $d/ci1 > $d/ci2.s
cmp "$1" $d/ci2.s || fail "the compiler built here emits other text than the one that built it"
build $d/ci2.s $d/ci2
printf '%s\n' "$src" | $d/ci2 > $d/ci3.s
cmp $d/ci2.s $d/ci3.s || fail "no fixed point: the compiler built by itself emits other text"
echo "fixed point: ok"
status=0
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
for mode in "" "NIHIL_O0=1" "NIHIL_GC_TORTURE=1"; do
    echo "== tests ${mode:-(as usual)}"
    env $mode NIHILC1=$d/ci2 bash linux-arm64/test.sh | tee "$work/t.txt"
    grep -q ' 0 failed, 0 did not link, 0 did not compile' "$work/t.txt" || status=1
done
exit $status
