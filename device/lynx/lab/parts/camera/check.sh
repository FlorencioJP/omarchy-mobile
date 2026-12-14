#!/bin/bash
set -eu
symbol() { fdtget combined.dtb /__symbols__ "$1"; }
for n in 1 2 3; do
    path="$(symbol hsi2c_$n)/camera@1a"
    test "$(fdtget combined.dtb "$path" google,readable-registers)" = '22 23'
    test "$(fdtget combined.dtb "$path" io-supply)" = "$(fdtget combined.dtb "$(symbol ldo12s)" phandle)"
done
for i in {1..8}; do
    mv=(0 2850 2800 1800 2850 2850 1200 1200 1050)
    for bound in min max; do
        test "$(fdtget combined.dtb "$(symbol cam_ldo$i)" regulator-$bound-microvolt)" = "${mv[$i]}000"
    done
done
