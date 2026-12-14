#!/bin/bash
set -eu
handle() { fdtget combined.dtb "$(fdtget combined.dtb /__symbols__ "$1")" phandle; }
test "$(fdtget combined.dtb /fingerprint reset-gpios)" = "$(handle gpp1) 1 1"
test "$(fdtget combined.dtb /fingerprint interrupts-extended)" = "$(handle gpa9) 2 1"
test "$(fdtget combined.dtb /fingerprint vdd-supply)" = "$(handle ldo15s)"
