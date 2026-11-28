#!/bin/bash
# dev.sh [TEST…] — the compiler as it is in src1/, built straight into ARM64 by the native compiler
# (build/macos/nihilc1-dev), then each test (tests/stage1/NAME) compiled with it (-native) and
# compared with its .out / .err
#   NIHILC1_NATIVE=path   the native compiler that builds src1/ (default: build/macos/nihilc1-native)
set -u
cd "$(dirname "$0")/.."
make -s build/prelude_text.nihil build/native_text.nihil build/std_text.nihil || exit 1
w=build/macos/dev; mkdir -p $w
seed=${NIHILC1_NATIVE:-build/macos/nihilc1-native}
printf '%s\n' "-native $PWD/src1/nihilc1.nihil" | "$seed" > $w/c.s 2> $w/c.msg || { cat $w/c.msg; exit 1; }
clang -arch arm64 -o build/macos/nihilc1-dev $w/c.s || exit 1
for t in "$@"; do
  src=tests/stage1/$t.nihil
  if [ -f tests/stage1/$t.err ]; then
    printf '%s\n' "-native $PWD/$src" | build/macos/nihilc1-dev > /dev/null 2> $w/t.err
    grep -qF "$(cat tests/stage1/$t.err)" $w/t.err && echo "ok    $t" || { echo "FAIL  $t: $(head -2 $w/t.err)"; }
    continue
  fi
  printf '%s\n' "-native $PWD/$src" | build/macos/nihilc1-dev > $w/t.s 2> $w/t.msg || { echo "FAIL  $t (compile): $(head -3 $w/t.msg)"; continue; }
  clang -arch arm64 -o $w/t.bin $w/t.s || { echo "FAIL  $t (link)"; continue; }
  $w/t.bin > $w/t.out 2> $w/t.stderr < /dev/null
  if cmp -s $w/t.out tests/stage1/$t.out; then echo "ok    $t"; else echo "FAIL  $t:"; diff tests/stage1/$t.out $w/t.out | head -12; head -3 $w/t.stderr; fi
done
