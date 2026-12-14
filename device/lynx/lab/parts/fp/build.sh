#!/bin/bash
set -eu
bash /local/parts/build.sh gnss
mkdir -p /work/lynx-fp
cd /work/lynx-fp
cp /work/src/drivers/misc/goodix-fp.c .
echo 'obj-m := goodix-fp.o' > Makefile
make -C /work/src O=/work/native ARCH=arm64 LLVM=1 M="$PWD" modules
