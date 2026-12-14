#!/bin/bash
set -euo pipefail
cd /work/src
mkdir -p /work/lynx-audio
sed '/^\/dts-v1\/;/d; /^\/plugin\/;/d' /local/out/mobile-userspace/device/cheetah/overlays/aoc-sound-test.dtso > /work/lynx-audio/links.dtsi
bash /local/parts/build.sh audio
bash /local/parts/build.sh ampbus
bash /local/parts/audio/mics.sh
cp -r drivers/soc/google/aoc/alsa /work/lynx-audio/
cp -r drivers/soc/google/aoc/uapi drivers/soc/google/aoc/*.h /work/lynx-audio/
make -j8 -C /work/src O=/work/native ARCH=arm64 LLVM=1 M=/work/lynx-audio/alsa CONFIG_GS201_AOC_ALSA=m modules > /work/lynx-audio/build.log 2>&1 || { grep -E 'error:|ERROR:' /work/lynx-audio/build.log|head -14;exit 1; }
for m in /work/lynx-audio/alsa/*.ko;do echo "$m";modinfo -F depends "$m";done
