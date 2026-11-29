#!/bin/bash
# linux-arm64/test.sh — the test battery (tests/ and tests/stage1/) compiled straight into ARM64 for
# Linux by the compiler (-native-linux), its runtime (src1/native.nihil, native_linux.nihil and the
# C functions of src1/nhlibc.c), assembled with as and linked with ld alone: no C library. Compared
# with each test's .out, .code and .stderr (SPEC §13). Runs on Linux on ARM64.
#   NIHIL_O0=1: no optimizations; NIHILC1=path: the compiler (default build/linux-arm64/nihilc1)
cd "$(dirname "$0")/.."
T=build/linux-arm64/tc
mkdir -p $T
native=${NIHILC1:-build/linux-arm64/nihilc1}
opt=""; [ "${NIHIL_O0:-0}" = 1 ] && opt="-O0 "
ok=0; failed=0; skipped=0; nolink=0
for src in tests/*.nihil tests/stage1/*.nihil; do
  n=$(echo $src | tr / _); name=${src%.nihil}
  if ! printf "%s\n" "$opt-native-linux $PWD/$src" | $native > $T/$n.s 2> $T/$n.msg; then skipped=$((skipped + 1)); continue; fi
  if ! { as -o $T/$n.o $T/$n.s && ld -static -o $T/$n.bin $T/$n.o; } 2> $T/$n.lerr; then
    nolink=$((nolink + 1)); echo "LINK    $src: $(head -c 200 $T/$n.lerr)"; continue
  fi
  input=/dev/null; [ -f $name.in ] && input=$name.in
  args=(); [ -f $name.args ] && while IFS= read -r a || [ -n "$a" ]; do args+=("$a"); done < $name.args
  timeout ${TIMEOUT:-60} $T/$n.bin ${args[@]+"${args[@]}"} < $input > $T/$n.out 2> $T/$n.err; code=$?
  exp=0; [ -f $name.code ] && exp=$(cat $name.code)
  : > $T/$n.exp; [ -f $name.out ] && cp $name.out $T/$n.exp
  if [ "$code" != "$exp" ]; then failed=$((failed + 1)); echo "FAILED  $src: exit $code, expected $exp $(head -c 120 $T/$n.err)"; continue; fi
  if ! cmp -s $T/$n.out $T/$n.exp; then failed=$((failed + 1)); echo "FAILED  $src: output differs"; diff $T/$n.exp $T/$n.out | head -6; continue; fi
  if [ -f $name.stderr ] && ! cmp -s $T/$n.err $name.stderr; then failed=$((failed + 1)); echo "FAILED  $src: stderr differs"; diff $name.stderr $T/$n.err | head -4; continue; fi
  ok=$((ok + 1))
done
echo "$ok passed, $failed failed, $nolink did not link, $skipped did not compile"
