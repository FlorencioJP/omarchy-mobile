#!/bin/bash
set -eu
bus=$(fdtget combined.dtb /__symbols__ hsi2c_8)
test "$(fdtget -l combined.dtb "$bus")" = haptic-driver@43
test "$(fdtget combined.dtb "$bus/haptic-driver@43" cirrus,lra-f0-hz)" = 170
test "$(fdtget combined.dtb "$bus/haptic-driver@43" cirrus,boost-ctl-microvolt)" = 10000000
