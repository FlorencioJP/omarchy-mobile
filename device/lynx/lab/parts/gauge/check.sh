#!/bin/bash
set -eu
bus=$(fdtget combined.dtb /__symbols__ hsi2c_13)
test "$(fdtget combined.dtb "$bus/fuel-gauge@36" shunt-resistor-micro-ohms)" = 5000
test "$(fdtget -l combined.dtb "$bus")" = fuel-gauge@36
