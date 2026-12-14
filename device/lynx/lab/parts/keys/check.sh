#!/bin/bash
set -eu
for pair in power:116 vol-up:115 vol-down:114; do
    test "$(fdtget combined.dtb /gpio-keys/button-${pair%:*} linux,code)" = "${pair#*:}"
done
