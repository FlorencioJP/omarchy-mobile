# Pixel 7a (lynx) development sources • 14 December 2026

**For offline review.** This is a snapshot of experiments on one Pixel 7a.
There is no installer here. Do not copy the service files into a running
system or flash the output of the historical packing scripts. The test
kernel lacks dedicated Wi-Fi DMA isolation. Some scripts change hardware
power states, start a watchdog or assume a private recovery setup.
They can interrupt a session, reboot the phone or damage hardware.
No release image, firmware, keys, calibration, biometric data, network
profiles or private logs are included.

Start with the [device page](https://omamobile.org/devices/lynx/) and
[tracking issue](https://github.com/derekross/omamobile/issues/36).
The links below distinguish measured results from proposed changes.
Do not install images intended for another Pixel.

## Where to look

- [Wi-Fi and Bluetooth](wifi-baseline/native/). The local startup sequence is
  in `boot`, `guard.py` and `stage`. AoC reaches 82 services before PCIe,
  ath11k and Bluetooth. See the [two reboot tests](https://github.com/derekross/omamobile/issues/36#issuecomment-7652322959).
  `modules.sh` includes the later FUSE fix for the session document portal.
  The Wi-Fi kernel work is latentoperator's experimental revision
  `3fd82de7aefe7eed42453271ef60ef6d29e4bbf0`. The local kernel and its
  original wifi1 configuration are external inputs.
- [Board tests](parts/). Keys, charging, gauge, torch, haptics, USB,
  sensors and the GPU test trace back to the [hardware report](https://github.com/derekross/omamobile/issues/36#issuecomment-7657853468).
  See pgattic's kernel PRs #404–407 for integration. The local charger
  profile capped the voltage at 4350 mV and reported Full at 93%.
  The [panel test](parts/panel/) uses [cx3301J's work](https://github.com/cx3301J/linux-omarchy-mobile/tree/7b27822751dffb137bdfcb1af865689b67a3f4da).
- [Audio](parts/audio/) and [amplifier bus](parts/ampbus/). The speaker
  test requires calibration from the same device and the protection
  service. Never bypass these checks. Microphone and speaker tests were
  local. The modem tests in [modem](parts/modem/) were without a SIM.
  Calls, SMS, data and emergency calls were not established.
- [GNSS](parts/gnss/) and [fingerprint](parts/fp/). These historical
  overlays combine the PMIC and sensor. Do not stack them on the new
  [PMIC](https://github.com/derekross/linux-omamobile/pull/413),
  [GNSS](https://github.com/derekross/linux-omamobile/pull/414) or
  [Goodix](https://github.com/derekross/linux-omamobile/pull/415) changes.
  The new versions keep the devices disabled. See the
  [runner](https://github.com/derekross/omamobile/pull/1437) and
  [lock layout](https://github.com/derekross/omamobile/pull/1438).
- [Camera power](parts/camera/), [routing and processing](parts/stream/),
  [main camera](parts/maincam/). Use the [extractor proposal](https://github.com/derekross/omamobile/pull/1386)
  with your own HAL. The camera test modules depend on local driver revisions
  and bus numbering. JPEG capture worked on all three cameras. Frame drops and
  link errors remain. NFC enumeration is not a tag or payment test.
  See [camera, NFC and sleep results](https://github.com/derekross/omamobile/issues/36#issuecomment-7670657830).
- [Sleep default](https://github.com/derekross/omamobile/pull/1388) and
  [wake mask](https://github.com/derekross/linux-omamobile/pull/412).
  Only suspend-to-idle was tested.

## Repeat the offline overlay checks

Use a disposable Linux environment with Bash, Clang, dtc, fdtoverlay and
fdtget. Mount the repository at `/repo` and this directory at `/local`, both read-only. Mount the matching kernel
source at `/work/src` and its build output at `/work/native`. The checks
need a symbol-enabled `arch/arm64/boot/dts/exynos/google/gs201-lynx.dtb`
from the local `7.3.0-rc6-omamobile-lynx-aoc1` build. They do not use a
phone, root access, vendor binaries or a network.

Run `bash /local/check-overlays`. Expect 13 lines beginning with `ok -`.
Stop at the first error. This validates selected device-tree properties,
not driver operation. The local tests cover separate overlays and the
GNSS → camera → stream → maincam chain. They do not validate loading
everything together. The local dtc run also reported 11 warnings on
the audio clock names and camera graph fragments. The combined camera
trees passed the endpoint checks in this snapshot. No result from this script authorizes a flash.

The remaining scripts are historical source references. Paths such as
`out/mobile-userspace`, private manifests, local tools and files under
`/run/lynx` describe the original build and are not bundled. Files are
stored without executable bits so this branch cannot launch services on
checkout. Review the matching upstream PRs before reusing a component.
