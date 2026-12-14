#!/bin/bash
# Offline only. Arguments: packed lynx DTB, new scratch directory.
set -euo pipefail
base=$1
out=$2
here=$(cd "$(dirname "$0")" && pwd)
test "$(fdtget "$base" / model)" = "Google Pixel 7a"
test "$(fdtget "$base" /soc@0/pcie@11920000 status)" = disabled
mkdir "$out"
# The two unit addresses already have reg on the base tree.
dtc -Wno-unit_address_vs_reg -@ -I dts -O dtb -o "$out/lynx.dtbo" "$here/lynx-modem.dtso"
dtc -@ -I dts -O dtb -o "$out/cpif.dtbo" "$here/../../out/mobile-userspace/device/cheetah/overlays/modem-cpif-test.dtso"
dt="$out/combined.dtb"
dtc -@ -I dts -O dtb -o "$out/packet.dtbo" "$here/../../out/mobile-userspace/device/cheetah/overlays/modem-cpif-pktproc.dtso"
fdtoverlay -i "$base" -o "$dt" "$out/lynx.dtbo" "$out/cpif.dtbo" "$out/packet.dtbo"
for dir in dl ul; do
    test "$(fdtget "$dt" /cpif "pktproc_${dir}_support")" = 1
done
node=/soc@0/pcie@11920000/modem
test "$(fdtget "$dt" "$node" status)" = disabled
test "$(fdtget "$dt" /cpif mif,name)" = s5300
test "$(fdtget "$dt" /cp-shmem compatible)" = samsung,exynos-cp-shmem
refs=()
for region in cp-rmem@ea400000 cp-msi@f6200000 cp-rmem1@e8000000; do
    path=/reserved-memory/$region
    test "$(fdtget -tx "$base" "$path" reg)" = "$(fdtget -tx "$dt" "$path" reg)"
    fdtget -p "$dt" "$path" | grep -qx no-map
    refs+=("$(fdtget -tx "$dt" "$path" phandle)")
done
test "$(fdtget -tx "$dt" "$node" memory-region)" = "${refs[*]}"
for path in /soc@0/pcie@11920000 /soc@0/phy@11950000 /soc@0/pcie@14520000 /soc@0/phy@14550000; do
    test "$(fdtget "$dt" "$path" status)" = okay
done
