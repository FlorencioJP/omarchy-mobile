#!/bin/bash
set -eu
symbol() { fdtget combined.dtb /__symbols__ "$1"; }
test "$(fdtget combined.dtb "$(symbol csis0_in)" remote-endpoint)" = "$(fdtget combined.dtb "$(symbol lynx_uw)" phandle)"
test "$(fdtget combined.dtb "$(symbol lynx_uw)" remote-endpoint)" = "$(fdtget combined.dtb "$(symbol csis0_in)" phandle)"
test "$(fdtget combined.dtb "$(symbol csis4_in)" remote-endpoint)" = "$(fdtget combined.dtb "$(symbol lynx_front)" phandle)"
test "$(fdtget combined.dtb "$(symbol lynx_front)" remote-endpoint)" = "$(fdtget combined.dtb "$(symbol csis4_in)" phandle)"
