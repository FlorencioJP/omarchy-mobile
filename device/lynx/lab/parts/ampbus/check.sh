#!/bin/bash
set -eu
for label in usi7 spi_7; do
    test "$(fdtget combined.dtb "$(fdtget combined.dtb /__symbols__ "$label")" status)" = okay
done
