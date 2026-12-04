# luci8021x

这是一个为 OpenWrt 提供基于底层网络守护进程（`netifd`）的 **原生的有线 IEEE 802.1X 客户端认证** 支持的插件项目。

通过此插件，你可以在 OpenWrt 的网络接口设置中，直接选择 `IEEE 802.1X Client` 协议对物理网口进行 EAP 认证（常用于校园网、企业网等环境）。

## 💡 特性

- **原生支持**：不使用后台定时脚本或魔改的外部程序，完全基于 OpenWrt 原生的 `netifd` + `wpa_supplicant` Ubus 总线通信，极其稳定，断线自动重连。
- **无缝集成**：完美集成于 LuCI 网页后台，只需像配置 PPPoE 一样简单地填入账号和密码。
- **兼容性广**：同时提供传统的 `.ipk` 安装包和适用于最新 ImmortalWrt / OpenWrt 25.12+ 架构的 `.apk` 安装包。

## 📥 下载与安装

本包依赖系统里已有带 ubus 支持的 `wpa_supplicant`。默认固件自带的 `wpad-basic` 已经满足；如果你的固件只有 `wpad-mini` 或者完全没装，请先装 `wpad-basic`、`wpad`、`wpa-supplicant` 之一，否则接口会在界面上报 `wpa_supplicant is not available`。

进入项目的 [Releases 页面](https://github.com/M1s4k1/luci8021x/releases)，根据你的系统版本下载安装包：

- **OpenWrt 24.10 以前的版本（使用 opkg）**：
  下载 `ipk` 格式的包：
  - `ieee8021xclient_X-rX_all.ipk` (底层协议脚本)
  - `luci-proto-ieee8021xclient_X-rX_all.ipk` (LuCI 界面)
  - `luci-i18n-ieee8021xclient-zh-cn_X-rX_all.ipk` (可选，简体中文界面)
  
  上传到路由器后执行：
  ```bash
  opkg install ieee8021xclient_*.ipk luci-proto-ieee8021xclient_*.ipk luci-i18n-ieee8021xclient-zh-cn_*.ipk
  ```

- **OpenWrt / ImmortalWrt 25.12 及更新版本（使用 apk）**：
  下载 `apk` 格式的包：
  - `ieee8021xclient-X-rX.apk` (底层协议脚本)
  - `luci-proto-ieee8021xclient-X-rX.apk` (LuCI 界面)
  - `luci-i18n-ieee8021xclient-zh-cn-X-rX.apk` (可选，简体中文界面)
  
  上传到路由器后执行（若提示签名未信任可加 `--allow-untrusted`）：
  ```bash
  apk add --allow-untrusted ieee8021xclient-*.apk luci-proto-ieee8021xclient-*.apk luci-i18n-ieee8021xclient-zh-cn-*.apk
  ```

> **注意：** 安装过程中会自动触发 `/etc/init.d/network restart` 以加载新协议。如果不幸没有自动加载，请在网页手动重启路由器，或在终端输入 `/etc/init.d/network restart`。

## 🚀 使用方法

1. 登录路由器的 LuCI 管理页面，进入 **网络 -> 接口**。
2. 点击 **“添加新接口...” (Add new interface...)**。
3. **名称**：随意填写，例如 `wan_auth`。
4. **协议**：选择 **`IEEE 802.1X Client`**。
5. **设备**：选择你实际连接校园网/认证网络的**物理网口**（例如 `eth1`）。802.1X 必须工作在二层物理设备上，**不能选 `@` 开头的逻辑别名接口**：弹出的编辑页里这类别名已经被自动过滤，但“添加新接口”向导里仍然会列出来，需要自己避开。
6. 点击**提交**，在弹出的常规设置页面中，填入你的：
   - **EAP 方法**（必选，从下拉列表中选择，默认 `PEAP`；常见校园网用 `PEAP` 或 `TTLS`）
   - **认证用户名**（Identity）
   - **认证密码**（Password）
7. 切换到**高级设置**选项卡，如果有需要，可以填写 **阶段 2 选项 (Phase 2 options)**（PEAP 常用 `auth=MSCHAPV2`，TTLS 常用 `autheap=MSCHAPV2`）。
8. 点击 **“保存并应用”**。

认证成功后，该物理网口便会被上级交换机放行。此时，你可以让原本绑定在该物理网口上的 `wan` 接口通过 DHCP 或 PPPoE 正常获取 IP 并上网。

## ⚠️ 从旧版本升级

- 口令一律按字面值加引号写入：裸的 32 位十六进制口令不再被 wpa_supplicant 当成 NT 哈希。要使用 NT 哈希，请写成 `hash:` 加 32 位十六进制。
- `eap_workaround` 改为按配置值生效（界面上默认仍然开启）。
- EAP 方法不再提供“自动”，新建接口默认选 PEAP；没有 `eap=` 的配置 wpa_supplicant 无法启动认证。
- 阶段 2 私钥密码的 UCI 选项名由 `private_key2_passwd` 改为 `private_key_passwd2`（与上游一致），升级后该栏会变空，需要重新填写。

## 🛠️ 自行编译

两个包都按 OpenWrt feed 包的写法组织（`luci-proto-ieee8021xclient/Makefile` 引用的是 `$(TOPDIR)/feeds/luci/luci.mk`），需要在 OpenWrt 源码树里构建：

```bash
./scripts/feeds update luci
./scripts/feeds install luci

ln -s /path/to/luci8021x/net/ieee8021xclient package/ieee8021xclient
ln -s /path/to/luci8021x/luci-proto-ieee8021xclient package/luci-proto-ieee8021xclient

make menuconfig    # Network -> ieee8021xclient；LuCI -> Protocols -> luci-proto-ieee8021xclient
make package/ieee8021xclient/compile V=s
make package/luci-proto-ieee8021xclient/compile V=s
```

这样构建时 `luci.mk` 会自动把 `po/zh_Hans` 编成独立的 `luci-i18n-ieee8021xclient-zh-cn` 包。不想搭构建环境的话，直接推 tag，仓库的 Actions 会同时产出 ipk 和 APKv3 包并挂到 Release。

## 📄 许可证

本项目以 **GPL-2.0-or-later** 发布，完整条款见 [LICENSE](LICENSE)。

底层协议脚本源自 OpenWrt packages 中 David Yang `<mmyangfl@gmail.com>` 的 `ieee8021xclient`，并由本项目继续修改维护；LuCI 界面、打包脚本与中文翻译为本项目新增。

