# ddns-go-merlin

<p align="right">
    <a href="../README.md">English</a> | <strong>中文</strong>
</p>

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)<br>
[![CI](https://github.com/lutianyu2001/ddns-go-merlin/actions/workflows/ci.yml/badge.svg)](https://github.com/lutianyu2001/ddns-go-merlin/actions/workflows/ci.yml)

在 Asuswrt-Merlin 路由器上运行 [ddns-go](https://github.com/jeessy2/ddns-go) 的 Entware 软件包，所有设置都在路由器自己的管理页面里完成。

## 目录

- [概述](#概述)
- [功能特性](#功能特性)
- [前置要求](#前置要求)
- [安装](#安装)
- [用法](#用法)
- [测试](#测试)
- [兼容性](#兼容性)
- [第三方软件](#第三方软件)
- [免责声明](#免责声明)
- [许可证](#许可证)

## 概述

ddns-go 会在公网 IP 变化时自动更新域名解析。在路由器上运行时，它可以直接从 WAN 口读取公网 IPv4 和 IPv6 地址。本软件包原样带上 ddns-go，启动时关闭它自带的网页，因此它不监听任何端口。设置页面在路由器左侧菜单的“外部网络(WAN)”下方，沿用路由器自己的登录。

## 功能特性

- IPv4 和 IPv6 各有一个章节，分别启用和设置
- 可以通过网卡、接口或命令获取 IP
- 可以同时使用多份配置，适合域名分属不同服务商或不同账号的情况
- 支持 ddns-go 6.18.1 的 28 家 DNS 服务商，其他服务商可以用 Callback，还支持 Webhook 通知
- 可以从文件或剪贴板导入 ddns-go 的配置
- 可以移除 ddns-go 新建的解析记录，支持 Cloudflare
- 路由器自带的 DDNS 状态与 ddns-go 同步
- 页面有中文和英文，跟随路由器的语言设置

## 前置要求

路由器上需要：

- Asuswrt-Merlin 3004.388.9 或更高版本，或 3006.102.3 或更高版本，从这两个版本起固件自带 `jq`
- 在“系统管理 - 系统设置”中开启 **Enable JFFS custom scripts and configs**
- U 盘或移动硬盘上已安装 [Entware](https://github.com/Entware/Entware/wiki)，架构为 `aarch64-3.10`

用来打包的 Linux 电脑上需要：

- `bash`、`curl`、GNU `tar` 和 `gzip`

## 安装

1. 打包。脚本会下载 ddns-go 和 js-yaml，用 `upstream.conf` 里的 SHA-256 校验，然后生成 `dist/ddns-go-merlin-<VERSION>-aarch64-3.10.ipk`：

   ```bash
   git clone https://github.com/lutianyu2001/ddns-go-merlin.git
   cd ddns-go-merlin
   scripts/build-ipk.sh
   ```

2. 把软件包复制到路由器并安装。`<ROUTER>` 是路由器的 SSH 地址，`<VERSION>` 是软件包的版本号：

   ```bash
   scp -O dist/ddns-go-merlin-<VERSION>-aarch64-3.10.ipk <ROUTER>:/tmp/
   ssh <ROUTER> opkg install /tmp/ddns-go-merlin-<VERSION>-aarch64-3.10.ipk
   ```

3. 刷新路由器的管理页面，左侧菜单中会出现 **DDNS-Go**。

卸载软件包：

```bash
ssh <ROUTER> opkg remove ddns-go-merlin
```

设置会留在 `/opt/etc/ddns-go-merlin/` 中，供以后重新安装时使用。如果不再需要，删除这个目录即可。

*如果想用自己的 opkg 软件源分发，把 `.ipk` 放进一个目录，再运行 `scripts/make-feed.sh <FEED_DIR>`，它会在目录里生成 `Packages` 和 `Packages.gz`。*

## 用法

在路由器左侧菜单中打开 **DDNS-Go**，填写 DNS 服务商和域名，打开 **启用 ddns-go**，然后点击 **应用本页面设置**。

点击 **更新域名解析** 会重启 ddns-go，让它马上比对 IP 并更新解析记录。

### 移除域名解析

**移除域名解析** 会删除 ddns-go 新建的解析记录，并关闭 ddns-go，目前只支持 Cloudflare。ddns-go 每新建一条记录，软件包就会在它的备注开头加上 `【DDNS-GO】`。没有这个标记的记录不会删除，所以使用 ddns-go 之前就有的记录会留下，IP 是 ddns-go 最后一次更新的值。

### 导入 ddns-go 的配置

**导入配置** 可以读取在别处运行的 ddns-go 的配置文件 `.ddns_go_config.yaml`。它位于运行 ddns-go 的用户的主目录中，用 Docker 运行时位于挂载到 `/root` 的目录中。

注意：导入之后，通过网卡获取的是**路由器自己的** IP。IPv6 尤其需要检查，因为原来的地址可能属于之前运行 ddns-go 的那台设备。

### 路由器自带的 DDNS

Asuswrt-Merlin 的其他功能会用到自带 DDNS 中的主机名，例如生成 WireGuard 客户端配置。要让这些功能正常工作，请在“外部网络(WAN) - DDNS”中将服务器设为 **Custom**，并填写主机名。

软件包会通过 `/jffs/scripts/ddns-start` 向固件报告 DDNS 状态。如果原来已有这个脚本，它会另存为 `ddns-start.before-ddns-go-merlin`，停用 ddns-go 或卸载软件包时恢复。

### 命令行

| 命令 | 说明 |
| --- | --- |
| `/opt/sbin/ddns-go-merlin status` | 显示 ddns-go 是否在运行 |
| `/opt/sbin/ddns-go-merlin start` | 启动 ddns-go，需要先在页面上启用 |
| `/opt/sbin/ddns-go-merlin stop` | 停止 ddns-go |
| `/opt/sbin/ddns-go-merlin restart` | 重启 ddns-go |
| `/opt/sbin/ddns-go-merlin records` | 列出 **移除域名解析** 将会删除的记录 |
| `/opt/etc/init.d/S99ddns-go-merlin restart` | 重新挂载页面并重启 ddns-go |

页面提示路由器没有响应时，请运行最后一条命令。如果仍然没有响应，可能是设置内容超出了路由器网页服务器的限制，请删除不需要的配置。

| 路径 | 内容 |
| --- | --- |
| `/opt/etc/ddns-go-merlin/settings.json` | 全部设置，包括密钥，只有所有者可以读取 |
| `/opt/var/log/ddns-go-merlin.log` | ddns-go 的日志，超过 128 KiB 时只保留最后 400 行 |

## 测试

```bash
scripts/build-ipk.sh
tests/run.sh
```

测试会在临时目录中模拟一台路由器来运行后端脚本，并用打包时下载的 js-yaml 读取几份 ddns-go 配置样例。测试需要 `jq`、`openssl` 和 Node.js，不会连接任何路由器。

## 兼容性

已测试：

- 路由器：ASUS GT-AX11000 Pro，Asuswrt-Merlin 3006.102.9
  - [ddns-go](https://github.com/jeessy2/ddns-go) 6.18.1

## 第三方软件

本仓库不包含第三方代码，打包生成的软件包中带有以下软件。它们的协议原文安装在 `/opt/share/ddns-go-merlin/licenses/` 中。

| 软件 | 用途 | 协议 | 原文 |
| --- | --- | --- | --- |
| [ddns-go](https://github.com/jeessy2/ddns-go) | 作者发布的程序，以及其中的 DNS 服务商列表 | MIT | `ddns-go.LICENSE` |
| 编译进 ddns-go 的组件 | Go、Go 模块，以及它自带网页的样式表 | MIT、BSD-3-Clause、Zlib、Apache-2.0 | `ddns-go-components.txt` |
| [js-yaml](https://github.com/nodeca/js-yaml) | 读取导入的配置 | MIT | `js-yaml.LICENSE` |

`upstream.conf` 列出了每个组件的版本和 SHA-256。如果 ddns-go 程序中的组件与这份列表不一致，打包会中止。

## 免责声明

This project is not affiliated with, endorsed by, or sponsored by ddns-go or its maintainers. "ddns-go" refers to the software developed by jeessy2 (https://github.com/jeessy2/ddns-go) and is referenced here solely for descriptive purposes.

This project is not affiliated with, endorsed by, or sponsored by Asuswrt-Merlin or its maintainers. "Asuswrt-Merlin" refers to the software developed by Eric Sauvageau (https://github.com/RMerl/asuswrt-merlin.ng) and is referenced here solely for descriptive purposes.

This project is not affiliated with, endorsed by, or sponsored by ASUSTeK Computer Inc. "ASUS" is a trademark of ASUSTeK Computer Inc. and is referenced here solely for descriptive purposes.

## 许可证

Copyright 2026 Tianyu (Sky) Lu

The entire repository is licensed under the Apache License, Version 2.0 
(the "License"); you may not use any file in this repository except in 
compliance with the License. You may obtain a copy of the License at

```plaintext
http://www.apache.org/licenses/LICENSE-2.0
```

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
