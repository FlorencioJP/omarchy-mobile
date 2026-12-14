#!/bin/bash
set -eu
dsi=$(fdtget combined.dtb /__symbols__ dsi0)
dc=$(fdtget combined.dtb /__symbols__ decon0)
test "$(fdtget combined.dtb "$dsi/panel@0" compatible)" = samsung,s6e3fc5
test "$(fdtget combined.dtb "$dc" memory-region-names)" = boot-framebuffer
test "$(fdtget combined.dtb "$dc" status)" = okay
