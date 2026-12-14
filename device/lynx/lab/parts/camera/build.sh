#!/bin/bash
set -eu
bash /local/parts/build.sh gnss
bash /local/parts/build.sh camera
cd /work/lynx-camera
cp /work/src/drivers/soc/google/gs201-cam-power.c .
# All three lynx sensors turn MCLK off before asserting reset.
patch -F0 -p0 < /local/parts/camera/clock-first.patch
cp /local/parts/camera/{lynx-mclk,lynx-domains}.c .
echo 'obj-m := gs201-cam-power.o lynx-mclk.o lynx-domains.o' > Makefile
make -C /work/src O=/work/native ARCH=arm64 LLVM=1 M="$PWD" modules
