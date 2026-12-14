#!/bin/bash
set -eu
node=$(fdtget combined.dtb /__symbols__ hsi2c_8)/nfc@8
handle() { fdtget combined.dtb "$(fdtget combined.dtb /__symbols__ "$1")" phandle; }
test "$(fdtget combined.dtb "$node" reg)" = 8
test "$(fdtget combined.dtb "$node" reset-gpios)" = "$(handle gph1) 5 0"
test "$(fdtget combined.dtb "$node" interrupts-extended)" = "$(handle gpa9) 1 4"
test "$(fdtget combined.dtb "$node" clocks)" = "$(handle pmu_system_controller) 1"
