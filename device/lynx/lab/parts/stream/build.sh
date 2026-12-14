#!/bin/bash
set -eu
bash /local/parts/build.sh stream
cd /work/lynx-stream
python3 /local/parts/stream/adapt.py
cp /work/src/drivers/media/i2c/lc898129.c .
echo 'obj-m := imx712.o imx787.o lc898129.o' > Makefile
make -C /work/src O=/work/native ARCH=arm64 LLVM=1 M="$PWD" modules
