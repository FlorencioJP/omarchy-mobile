#!/bin/bash
set -euo pipefail
bash /local/parts/build.sh panel
cd /work/lynx-panel
sha256sum -c /local/parts/panel/SHA256SUMS
# A running kernel cannot reserve another CMA region. Use the existing
# 384 MiB default CMA below 4 GiB on lynx. Keep the 32-bit DMA mask.
sed '/ret = of_reserved_mem_device_init_by_name(dev, dev->of_node, "pool");/,/ret = dma_set_mask_and_coherent/{
 /ret = of_reserved_mem_device_init_by_name/i\
        if (!dc->soc->panel_modes) {
 /ret = dma_set_mask_and_coherent/i\
        }
}' gs-decon.c > lynx-decon.c
cat > Makefile <<'MAKE'
obj-m := gs-decon.o gs-dsim-cmd.o panel-samsung-s6e3fc5.o
gs-decon-y := lynx-decon.o
MAKE
make -C /work/src O=/work/native ARCH=arm64 LLVM=1 M="$PWD" modules
for m in *.ko; do echo "$m $(modinfo -F depends "$m")"; done
