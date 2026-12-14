#!/bin/bash
# Run in the isolated kernel build volume after modules_install.
set -euo pipefail
rel=$(cat /work/native/include/config/kernel.release)
test "$rel" = 7.3.0-rc6-omamobile-lynx-aoc1
root=/work/modules
out=/work/selected
mkdir -p "$out/lib/modules/$rel"
cp "$root/lib/modules/$rel"/modules.{builtin,builtin.modinfo,order} "$out/lib/modules/$rel/"
depmod -b "$root" "$rel"
drivers=(trusty_core trusty_log trusty_ipc trusty_virtio gsa gs201_aoc_sysmmu mailbox_wc aoc_core phy_gs201_pcie pwrseq_qcom_wcn pci_pwrctrl_pwrseq pcie_gs201 ctr ccm gcm qrtr_mhi ath11k_pci)
drivers+=(acpm_protocol exynos_mailbox clk_acpm sec_acpm goodix_berlin_spi panthor hci_uart)
drivers+=(fuse) # xdg-document-portal mounts the session's document store.
for name in "${drivers[@]}"; do
    modprobe -d "$root" -S "$rel" --show-depends "$name"
done > /work/selected.list
while read -r op file _; do
    [[ $op == insmod ]] || continue
    [[ $file == "$root/"* ]]
    test "$(modinfo -F vermagic "$file" |cut -d' ' -f1)" = "$rel"
    (cd "$root"; cp --parents "${file#"$root"/}" "$out/")
done < /work/selected.list
depmod -b "$out" "$rel"
for name in "${drivers[@]}"; do
    modprobe -d "$out" -S "$rel" --show-depends "$name" >/dev/null
done
tar -C "$out" -czf /work/modules.tgz lib
du -h /work/modules.tgz
