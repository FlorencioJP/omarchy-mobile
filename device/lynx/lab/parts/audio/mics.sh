#!/bin/bash
set -eu
mkdir -p /work/lynx-mics
cd /work/lynx-mics
# Only the three always-on microphone supplies from the lynx factory DTBO.
sed -e '/^[[:space:]]*{ "LDO.*dmic/!{ /^[[:space:]]*{ "LDO/d; }' \
    -e 's/"gs201-aoc-rails"/"lynx-mic-rails"/' \
    /work/src/drivers/soc/google/gs201-aoc-rails.c > lynx-mic-rails.c
test "$(grep -c '^[[:space:]]*{ "LDO' lynx-mic-rails.c)" = 3
test "$(grep -c 'dmic.*1600000, 1950000' lynx-mic-rails.c)" = 3
echo 'obj-m := lynx-mic-rails.o' > Makefile
make -C /work/src O=/work/native ARCH=arm64 LLVM=1 M="$PWD" modules
