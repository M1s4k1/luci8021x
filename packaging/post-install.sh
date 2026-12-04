#!/bin/sh
# 安装后重启网络以加载新协议，并让 rpcd 重新读取 LuCI 资源。
[ -n "$IPKG_INSTROOT" ] && exit 0

/etc/init.d/network restart
/etc/init.d/rpcd restart
exit 0
