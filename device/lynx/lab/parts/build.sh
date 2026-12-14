#!/bin/bash
set -euo pipefail
case $1 in keys|torch|gauge|haptics|charger|panel|audio|ampbus|gnss|nfc|camera|stream|maincam) part=$1 ;; *) exit 2 ;; esac
mkdir -p "/work/lynx-$part"
cd "/work/lynx-$part"
clang -E -nostdinc -undef -D__DTS__ -x assembler-with-cpp -I /work/lynx-audio -I /work/src/scripts/dtc/include-prefixes "/local/parts/$part/$part.dtso" > overlay.dts
dtc -@ -I dts -O dtb -o overlay.dtbo overlay.dts
base=/work/native/arch/arm64/boot/dts/exynos/google/gs201-lynx.dtb
if [[ $part == camera ]]; then base=/work/lynx-gnss/combined.dtb; fi
if [[ $part == stream ]]; then base=/work/lynx-camera/combined.dtb; fi
if [[ $part == maincam ]]; then base=/work/lynx-stream/combined.dtb; fi
fdtoverlay -i "$base" -o combined.dtb overlay.dtbo
bash "/local/parts/$part/check.sh"
sed "s/gpu/$part/g; s/GPU/$part/g" /local/kernel/gpu-probe.c > "$part-probe.c"
python3 - "$part" <<'PY'
from pathlib import Path
import sys
part = sys.argv[1]
blob = Path('overlay.dtbo').read_bytes()
Path(part+'-probe-blob.h').write_text('static const unsigned char '+part+'_blob[] __aligned(8) = {' + ','.join(map(str, blob)) + '};\n')
PY
echo "obj-m := $part-probe.o" > Makefile
make -C /work/src O=/work/native ARCH=arm64 LLVM=1 M="$PWD" modules
test "$(modinfo -F vermagic "$part-probe.ko" | cut -d' ' -f1)" = "$(cat /work/native/include/config/kernel.release)"
