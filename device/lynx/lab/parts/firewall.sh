#!/bin/bash
# Keep experimental device drivers out of the system module search path.
set -euo pipefail
rel=$(cat /work/native/include/config/kernel.release)
test "$rel" = 7.3.0-rc6-omamobile-lynx-aoc1
root=/work/modules
out=/work/firewall
mkdir -p "$out/lib/modules/$rel"
cp "$root/lib/modules/$rel"/modules.{builtin,builtin.modinfo,order} "$out/lib/modules/$rel/"
modules=(nf_tables nft_compat nft_ct nft_reject_inet nft_reject_ipv4 nft_reject_ipv6
    nft_log nf_log_syslog nft_limit nft_fib_inet nft_fib_ipv4 nft_fib_ipv6 xt_addrtype
    xt_conntrack xt_hl ip6t_rt xt_limit xt_tcpudp xt_LOG xt_comment xt_multiport
    ipt_REJECT ip6t_REJECT)
for name in "${modules[@]}"; do
    modprobe -d "$root" -S "$rel" --show-depends "$name"
done > /work/netfilter.list
while read -r op file _; do
    [[ $op == insmod ]] || continue
    [[ $file == "$root/"* ]]
    test "$(modinfo -F vermagic "$file" |cut -d' ' -f1)" = "$rel"
    (cd "$root"; cp --parents "${file#"$root"/}" "$out/")
done < /work/netfilter.list
depmod -b "$out" "$rel"
cd "$out/lib/modules/$rel"
find kernel -name '*.ko' -printf '%f\n' |sort |xargs
tar czf /work/firewall.tgz .
