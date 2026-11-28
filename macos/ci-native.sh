#!/bin/bash
# macos/ci-native.sh — the ARM64 backend's checks for every push and pull request (.github/workflows/
# tests.yml): this checkout's compiler built straight into ARM64 (-native) from a seed (the latest
# release's macOS package, checked against its .sha256, or NIHIL_SEED=a native compiler already here),
# its fixed point, then the test battery compiled by it: as usual, without optimizations, and with the
# collector under pressure (NIHIL_GC_TORTURE=1).
set -eu
cd "$(dirname "$0")/.."
fail() { echo "macos/ci-native.sh: $*" >&2; exit 1; }
make -s build/std_text.nihil build/prelude_text.nihil build/native_text.nihil
mkdir -p build/macos
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
seed=${NIHIL_SEED:-}
if [ -z "$seed" ]; then
    url=${NIHIL_SEED_URL:-https://github.com/nihillang/nihil/releases/latest/download/nihil-macos-arm64.tar.gz}
    curl -fsSL "$url" -o "$work/nihil.tar.gz" || fail "could not download $url"
    curl -fsSL "$url.sha256" -o "$work/nihil.tar.gz.sha256" || fail "could not download $url.sha256"
    [ "$(cut -d ' ' -f 1 < "$work/nihil.tar.gz.sha256")" = "$(shasum -a 256 "$work/nihil.tar.gz" | cut -d ' ' -f 1)" ] ||
        fail "the package's checksum does not match"
    mkdir -p "$work/unpacked"
    tar -xzf "$work/nihil.tar.gz" -C "$work/unpacked" --strip-components 1
    seed=$work/unpacked/libexec/nihil/nihilc1-native
fi
[ -x "$seed" ] || fail "no native compiler at $seed"
src="-native $PWD/src1/nihilc1.nihil"
printf '%s\n' "$src" | "$seed" > build/macos/ci1.s
clang -arch arm64 -o build/macos/ci1 build/macos/ci1.s
printf '%s\n' "$src" | build/macos/ci1 > build/macos/ci2.s
clang -arch arm64 -o build/macos/ci2 build/macos/ci2.s
printf '%s\n' "$src" | build/macos/ci2 > build/macos/ci3.s
cmp build/macos/ci2.s build/macos/ci3.s || fail "no fixed point: the compiler built by itself emits other bytes"
echo "fixed point: ok"
# for the Linux on ARM64 job: this compiler as ARM64 text for Linux (linux-arm64/ci.sh builds it there)
mkdir -p build/linux-arm64
printf '%s\n' "-native-linux $PWD/src1/nihilc1.nihil" | build/macos/ci2 > build/linux-arm64/seed.s
status=0
for mode in "" "NIHIL_O0=1" "NIHIL_GC_TORTURE=1"; do
    echo "== tests ${mode:-(as usual)}"
    env $mode NIHILC1_NATIVE=build/macos/ci2 bash macos/test-native-c.sh | tee "$work/t.txt"
    grep -q ' 0 failed, 0 did not link, 0 did not compile' "$work/t.txt" || status=1
done
exit $status
