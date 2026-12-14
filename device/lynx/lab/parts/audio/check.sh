#!/bin/bash
set -eu
spi=$(fdtget combined.dtb /__symbols__ spi_7)
for cs in 0 1; do
    amp="$spi/amplifier@$cs"
    test "$(fdtget combined.dtb "$amp" cirrus,boost-cap-microfarad)" = 4
    test "$(fdtget combined.dtb "$amp" cirrus,boost-peak-milliamp)" = 2500
done
test "$(fdtget combined.dtb /sound-aoc compatible)" = google-aoc-snd-card
