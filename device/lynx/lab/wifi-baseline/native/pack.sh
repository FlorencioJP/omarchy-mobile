#!/bin/bash
# Mac, offline. First boot without modules. Supply them over SSH in /run.
set -euo pipefail
umask 077
cd "$(dirname "$0")/../.."
work=${1:?directory containing Image.gz and native.dtb}
out=${2:?new output directory}
ref=out/bt-pmu-images
avb=tools/avb/avbtool.py
key=tools/avb/test/data/testkey_rsa4096.pem
(cd "$ref" && shasum -a 256 -c SHA256SUMS)
mkdir "$out"
mkdir "$out/images"
img=$out/images
cp "$ref"/{DEVICE,dtbo.img,init_boot.img,vendor_boot.img} "$img/"
test "$(cat "$img/DEVICE")" = lynx
gzip -dc "$work/Image.gz" | lz4 -l -9 -q > "$out/kernel"
lz4 -dc "$out/kernel" | cmp - <(gzip -dc "$work/Image.gz")
dt=$out/lynx.dtb
cp "$work/native.dtb" "$dt"
test "$(fdtget "$dt" / model)" = 'Google Pixel 7a'
for dev in /trusty /soc@0/{gsa@17c90000,sysmmu@1a090000,mailbox@18300000,mailbox@18320000,mailbox@18340000,aoc@181d0000,pcie@14520000,phy@14550000}; do
    fdtget -p "$dt" "$dev" >/dev/null
    fdtput -t s "$dt" "$dev" status okay
done
# Factory DTBO index 9, fragment 97, aoc-board-id differs from DTBO header.
fdtput -t x "$dt" /soc@0/aoc@181d0000 google,board-id 30501
fdtput -t x "$dt" /soc@0/aoc@181d0000 google,board-rev 10000
bt="$(fdtget "$dt" /__symbols__ serial_apm1)/bluetooth"
fdtget -p "$dt" "$bt" >/dev/null
fdtput -t s "$dt" "$bt" status okay
fdtput -t s "$dt" /soc@0/pinctrl@11840000 status okay
args=$(fdtget "$ref/dtb.img" /chosen bootargs)
[[ $args == *omamobile.noresize* ]]
fdtput -t s "$dt" /chosen bootargs "$args systemd.unit=multi-user.target lynx_wifi=1"
python3 tools/mkbootimg/mkbootimg.py --header_version 4 --kernel "$out/kernel" --output "$img/boot.img"
python3 "$avb" add_hash_footer --image "$img/boot.img" --partition_name boot --partition_size 67108864 --algorithm SHA256_RSA4096 --key "$key" --rollback_index 1780617600 --prop com.android.build.boot.os_version:17 --prop com.android.build.boot.security_patch:2026-06-05
for name in boot init_boot; do
    python3 "$avb" verify_image --image "$img/$name.img" --key "$key"
done
python3 tools/mkbootimg/mkbootimg.py --header_version 4 --pagesize 2048 --base 0 --kernel_offset 0x10008000 --ramdisk_offset 0x11000000 --tags_offset 0x10000100 --dtb_offset 0x11f00000 --dtb "$dt" --vendor_bootconfig "$work/vendor_kernel_boot/bootconfig" --ramdisk_type 1 --ramdisk_name '' --vendor_ramdisk_fragment "$work/vendor_kernel_boot/vendor_ramdisk00" --vendor_boot "$img/vendor_kernel_boot.img"
for name in boot vendor_kernel_boot; do
    python3 tools/mkbootimg/unpack_bootimg.py --boot_img "$img/$name.img" --out "$out/$name" > "$out/$name.txt"
done
cmp "$out/boot/kernel" "$out/kernel"
cmp "$dt" "$out/vendor_kernel_boot/dtb"
cmp "$work/vendor_kernel_boot/vendor_ramdisk00" "$out/vendor_kernel_boot/vendor_ramdisk00"
test "$(lz4 -dc "$out/vendor_kernel_boot/vendor_ramdisk00" | tar -xOf - etc/omamobile-ufs-rw)" = userdata
(cd "$img" && shasum -a 256 ./*.img > SHA256SUMS)
