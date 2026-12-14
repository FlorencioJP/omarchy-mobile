#!/bin/bash
# Extract the owner's stock RAM firmware only; never installs or publishes it.
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")" && pwd)
docker run --rm -v "$root:/local:ro" -v "$root/out:/export:rw" \
  omarchy-lynx-kernel:20261025 bash -c '
set -euo pipefail
python3 - <<PY
from pathlib import Path
import hashlib,subprocess
base=Path("/export/wifi-firmware-common")
assert not base.exists(), "Inspect the previous firmware staging first"
directory=base/"usr/lib/firmware/updates/ath11k/WCN6855/hw2.1"
directory.mkdir(parents=True)
manifest=[]
files=[
 ("amss20.bin", "amss.bin", 5357568, "b4d284416002ba1aa85c5ca0d3e94a1b895f9f72aece3d59f74391f563facee4"),
 ("m3.bin", "m3.bin", 266684, "0330601857efd79de37c9e6197d5c5435c735b15d96d2d2314891fda71ac23ee")]
for source,name,size,digest in files:
    target=directory/name
    subprocess.run(["debugfs", "-R", "dump /firmware/"+source+" "+str(target), "/local/out/stock/vendor.img"],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    data=target.read_bytes()
    assert len(data)==size and data[:4]==b"\x7fELF", name
    assert hashlib.sha256(data).hexdigest()==digest, name
    manifest.append(digest+"  "+str(target.relative_to(base)))
assert b"WLAN.HSP.2.0.c12-00244" in (directory/"amss.bin").read_bytes()
(base/"SHA256SUMS").write_text("\n".join(manifest)+"\n")
print("LYNX_STOCK_COMMON_FIRMWARE_VERIFIED_NO_BOARD_CALIBRATION")
PY
cd /export/wifi-firmware-common
tar -czf ../wifi-firmware-common.tar.gz usr
echo WIFI_FIRMWARE_STAGED_NOT_INSTALLED
'
