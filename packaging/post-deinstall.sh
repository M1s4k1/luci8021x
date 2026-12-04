#!/bin/sh
# 卸载后把本包注册进 wpa_supplicant 的接口和配置清掉。
[ -n "$IPKG_INSTROOT" ] && exit 0

for f in /var/run/ieee8021xclient-*.ifname; do
	[ -f "$f" ] || continue
	ifname=$(cat "$f")
	[ -n "$ifname" ] && ubus call wpa_supplicant config_remove "{\"iface\":\"$ifname\"}" >/dev/null 2>&1
	rm -f "$f" "/var/run/wpa_supplicant-$ifname.conf"
done

/etc/init.d/network restart
exit 0
