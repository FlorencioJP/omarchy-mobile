#!/bin/bash
set -euo pipefail
mkdir -p /work/lynx-gpu
cd /work/lynx-gpu
cp /local/kernel/gpu-probe.c .
dtc -q -@ -I dts -O dtb -o gpu.dtbo /local/kernel/gpu-probe.dtso
python3 - <<'END'
from pathlib import Path
blob = Path('gpu.dtbo').read_bytes()
assert blob[:4] == bytes.fromhex("d00dfeed")
Path("gpu-probe-blob.h").write_text("static const unsigned char gpu_blob[] __aligned(8) = {" + ",".join(str(b) for b in blob) + "};\n")
END
printf 'obj-m := gpu-probe.o\n' > Makefile
make -C /work/src O=/work/native ARCH=arm64 LLVM=1 M=/work/lynx-gpu modules
llvm-objcopy --dump-section .notes=kernel.notes /work/native/vmlinux
sha256sum kernel.notes |sed 's@kernel.notes@/sys/kernel/notes@' > kernel-notes.sha256
