#!/bin/bash
set -euo pipefail
cd /work/src
out=/work/lynx-modem-packet
mkdir -p "$out"/{kernel,modules}
cp /work/native/.config "$out/kernel/.config"
scripts/config --file "$out/kernel/.config" -m PCIE_GS201_CP -m EXYNOS_MODEM_IF -m SHM_IPC -e CP_PKTPROC -e CP_PKTPROC_UL
export ARCH=arm64 LLVM=1
make -s O="$out/kernel" -j4 olddefconfig
grep -qx CONFIG_CP_PKTPROC=y "$out/kernel/.config"
grep -qx CONFIG_CP_PKTPROC_UL=y "$out/kernel/.config"
make -s O="$out/kernel" -j4 modules_prepare
scripts/diffconfig /work/native/.config "$out/kernel/.config"
cmp /work/native/include/config/kernel.release "$out/kernel/include/config/kernel.release"
cp /work/native/Module.symvers "$out/kernel/"
cp -r drivers/soc/google/cpif "$out/modules/"
cp drivers/pci/controller/dwc/pcie-gs201-cp.c "$out/modules/"
cat >"$out/modules/Kbuild" <<'KBUILD'
ccflags-y += -I/work/src/drivers/pci/controller/dwc
obj-m := pcie-gs201-cp.o cpif/
KBUILD
make -s O="$out/kernel" M="$out/modules" -j4 modules
cd "$out/modules"
for ko in pcie-gs201-cp.ko cpif/{shm_ipc,cpif}.ko; do
    test "$(modinfo -F vermagic "$ko" | cut -d' ' -f1)" = "$(cat /work/native/include/config/kernel.release)"
    echo "$ko depends: $(modinfo -F depends "$ko")"
done
k=$(cat /work/native/include/config/kernel.release)
dest="$out/private/lib/modules/$k"
mkdir -p "$dest/extra" "$out/private/modprobe.d"
cp /work/native/modules.{order,builtin,builtin.modinfo} "$dest/"
cp pcie-gs201-cp.ko cpif/{shm_ipc,cpif}.ko "/work/modules/lib/modules/$k/kernel/fs/f2fs/f2fs.ko" "$dest/extra/"
cp /parts/modem/lynx-modem.conf "$out/private/modprobe.d/"
depmod -b "$out/private" "$k"
for name in f2fs cpif; do
    modprobe -d "$out/private" -S "$k" --show-depends "$name"
done
for name in cpif shm_ipc pcie_gs201_cp; do
    test -z "$(modprobe -C "$out/private/modprobe.d" -d "$out/private" -S "$k" -b --show-depends "$name")"
done
