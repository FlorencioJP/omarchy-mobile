#!/bin/bash
set -euo pipefail
mkdir /work/native
cat > /work/native/.config
scripts/config --file /work/native/.config --set-str LOCALVERSION -omamobile-lynx-aoc1 --disable LOCALVERSION_AUTO --module TRUSTY --enable TRUSTY_IRQ --module TRUSTY_LOG --module TRUSTY_VIRTIO --module TRUSTY_VIRTIO_IPC --module GOOGLE_GSA --enable GOOGLE_GSA_TRUSTY --module GS201_AOC_SYSMMU --module GS201_AOC_BOOT --module GS201_AOC_RAILS --module GS201_AOC_MBOX --module GS201_AOC --module GS201_AOC_CHAR --enable ATH11K_DEBUG --enable ATH11K_DEBUGFS --disable DEBUG_INFO --enable DEBUG_INFO_NONE
export ARCH=arm64 LLVM=1 KBUILD_OUTPUT=/work/native
make olddefconfig
for m in TRUSTY TRUSTY_VIRTIO_IPC GOOGLE_GSA GS201_AOC GS201_AOC_MBOX ATH11K_PCI PCIE_GS201 POWER_SEQUENCING_QCOM_WCN; do grep -Fx CONFIG_$m=m /work/native/.config; done
grep -Fx CONFIG_GOOGLE_GSA_TRUSTY=y /work/native/.config
make -j9 Image.gz exynos/google/gs201-lynx.dtb
make -j9 modules
make -j6 modules_install INSTALL_MOD_PATH=/work/modules INSTALL_MOD_STRIP=1
echo BUILD_OK
