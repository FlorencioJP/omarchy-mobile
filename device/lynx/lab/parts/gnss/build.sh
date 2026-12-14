#!/bin/bash
set -eu
bash /local/parts/build.sh gnss
cd /work/lynx-gnss
cp -r /work/src/drivers/misc/bcm4775x .
make -C /work/src O=/work/native ARCH=arm64 LLVM=1 M="$PWD/bcm4775x" CONFIG_BCM4775X_GNSS=m -j4 modules
cp bcm4775x/bcm4775x-gnss.ko .
sha256sum gnss-probe.ko bcm4775x-gnss.ko >SHA256SUMS
