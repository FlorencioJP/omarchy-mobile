#!/bin/bash
set -eu
bus=$(fdtget combined.dtb /__symbols__ hsi2c_13)
test "$(fdtget combined.dtb "$bus/pmic@66" monitored-battery)" = "$(fdtget combined.dtb /battery phandle)"
test "$(fdtget combined.dtb /battery constant-charge-voltage-max-microvolt)" = 4350000
test "$(fdtget combined.dtb /battery constant-charge-current-max-microamp)" = 1266720
