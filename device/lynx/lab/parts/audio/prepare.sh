#!/bin/bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
pkg=$here/../../out/mobile-userspace/packages/omamobile-audio
patch -o protect "$pkg/bin/omamobile-speaker-protection" < "$here/lynx.patch"
chmod 700 protect
cp "$pkg/lib/speaker_dsp.py" "$pkg/wireplumber/51-omamobile-aoc.conf" .
sed 's/cheetah/lynx/g;s/0,3,2,-1/0,2,-1,-1/g;s/0, 3, 2/0, 2/' "$pkg/ucm2/Google/cheetah/HiFi.conf" > HiFi.conf
sed 's/cheetah/lynx/g;s/Pixel 7 Pro/Pixel 7a/' "$pkg/ucm2/conf.d/aoc-snd-card/aoc-snd-card.conf" > aoc-snd-card.conf
cp "$here"/{env,lynx-speaker-watch.service,start} .
