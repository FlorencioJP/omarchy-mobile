#!/bin/bash
set -eu
bus=$(fdtget combined.dtb /__symbols__ hsi2c_15)
test "$(fdtget combined.dtb "$bus/led-controller@63/led" led-max-microamp)" = 50000
test "$(fdtget combined.dtb "$bus/led-controller@63" compatible)" = ti,lm3644
