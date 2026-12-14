#!/bin/bash
set -euo pipefail
bash /local/parts/build.sh charger
cd /work/lynx-charger
src=/work/src/drivers/power/supply/max77759_charger.c
echo "5cb760a5e72e20bffc320b805f47958131fa5ec17a9682ca119f319af67d2b9b  $src" | sha256sum -c -
# Preserve hardware timers. Require the pack profile and report microvolts
# through power_supply, keeping the driver's internal units in mV.
patch -o max77759_charger.c "$src" < /local/parts/charger/lynx.patch
echo 'obj-m := max77759_charger.o' > Makefile
make -C /work/src O=/work/native ARCH=arm64 LLVM=1 M="$PWD" modules
cp /work/modules/lib/modules/*/kernel/drivers/mfd/max77759.ko .
