#!/bin/bash
set -eu
spi=$(fdtget combined.dtb /__symbols__ spi_5)
test "$(fdtget combined.dtb "$spi/gnss@0" compatible)" = brcm,bcm4775-gnss
test "$(fdtget combined.dtb "$spi" status)" = okay
test "$(fdtget combined.dtb "$spi/gnss@0" vddcore-supply)" = "$(fdtget combined.dtb "$(fdtget combined.dtb /__symbols__ acpm_ipc)/pmic-2/regulators/ldo9s" phandle)"
bash /local/parts/fp/check.sh
