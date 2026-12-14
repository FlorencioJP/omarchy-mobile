#!/bin/bash
set -eu
symbol() { fdtget combined.dtb /__symbols__ "$1"; }
test "$(fdtget combined.dtb "$(symbol csis1_in)" remote-endpoint)" = "$(fdtget combined.dtb "$(symbol lynx_main)" phandle)"
test "$(fdtget combined.dtb "$(symbol lynx_main)" remote-endpoint)" = "$(fdtget combined.dtb "$(symbol csis1_in)" phandle)"
sensor=/soc@0/usi@109000c0/i2c@10900000/camera@1a
test "$(fdtget combined.dtb "$sensor" rotation)" = 270
test "$(fdtget combined.dtb "$sensor" lens-focus)" = "$(fdtget combined.dtb "$(symbol lynx_focus)" phandle)"
