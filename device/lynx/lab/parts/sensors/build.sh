#!/bin/bash
set -eu
mkdir -p /work/lynx-sensors
cd /work/lynx-sensors
# Keep the kernel driver's ordering, voltage checks and enable-bit-only writes.
# Omit all three microphone rails. Do not unload the original AoC drivers.
sed -e '/^[[:space:]]*{ "LDO.*dmic/d' -e 's/"gs201-aoc-rails"/"lynx-sensor-rails"/' \
    /work/src/drivers/soc/google/gs201-aoc-rails.c > lynx-sensor-rails.c
test "$(grep -c '^[[:space:]]*{ "LDO' lynx-sensor-rails.c)" = 2
grep -q '{ "LDO7S sensors"' lynx-sensor-rails.c
grep -q '{ "LDO5S prox"' lynx-sensor-rails.c
echo 'obj-m := lynx-sensor-rails.o' > Makefile
make -C /work/src O=/work/native ARCH=arm64 LLVM=1 M=/work/lynx-sensors modules
