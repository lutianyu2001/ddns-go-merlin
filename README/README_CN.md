# ddns-go-merlin

<p align="right">
    <a href="../README.md">English</a> | <strong>中文</strong>
</p>

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![Release](https://img.shields.io/github/v/release/lutianyu2001/ddns-go-merlin)](https://github.com/lutianyu2001/ddns-go-merlin/releases/latest)<br>
[![CI](https://github.com/lutianyu2001/ddns-go-merlin/actions/workflows/ci.yml/badge.svg)](https://github.com/lutianyu2001/ddns-go-merlin/actions/workflows/ci.yml)

在 Asuswrt-Merlin 路由器上运行 [ddns-go](https://github.com/jeessy2/ddns-go)，直接在路由器的管理页面中设置。

<p align="center">
  <img alt="DDNS-Go 页面" src="../docs/page_CN.png" width="500">
</p>

## 目录

- [功能特性](#功能特性)
- [前置要求](#前置要求)
- [安装](#安装)
- [用法](#用法)
- [测试](#测试)
- [兼容性](#兼容性)
- [第三方软件](#第三方软件)
- [免责声明](#免责声明)
- [许可证](#许可证)

## 功能特性

- 支持 IPv4 和 IPv6，直接从 WAN 口读取 IP
- 支持 28 家 DNS 服务商、Callback 和 Webhook
- 支持同时使用多个服务商或账号
- 支持导入和导出 ddns-go 的配置文件
- 支持移除 ddns-go 新建的解析记录（Cloudflare）
- 与路由器自带的 DDNS 联动
- Asuswrt-Merlin 原生面板
- 中英文界面

## 前置要求

- Asuswrt-Merlin 3004.388.9、3006.102.3 或更高版本
- [Entware](https://github.com/Entware/Entware/wiki)，架构为 `aarch64-3.10` 或 `armv7-3.2`
- 在“系统管理 - 系统设置”中开启 **Enable JFFS custom scripts and configs**

## 安装

通过 SSH 在路由器上运行：

```bash
echo 'src/gz ddns-go-merlin https://github.com/lutianyu2001/ddns-go-merlin/releases/latest/download' >> /opt/etc/opkg.conf
opkg update
opkg install ddns-go-merlin
```

升级：

```bash
opkg update
opkg upgrade ddns-go-merlin
```

卸载：

```bash
opkg remove ddns-go-merlin
sed -i '/ddns-go-merlin/d' /opt/etc/opkg.conf
```

设置会一并删除，需要保留时请先[导出](#导入与导出)。

### 从源码构建

在 Linux 上运行，软件包生成在 `dist/` 中：

```bash
git clone https://github.com/lutianyu2001/ddns-go-merlin.git
cd ddns-go-merlin
scripts/build-ipk.sh
```

## 用法

在路由器左侧菜单中打开 **DDNS-Go**。

### 移除域名解析

**移除域名解析** 会关闭 ddns-go，并删除它在 Cloudflare 上新建的记录。这些记录的备注以 `【DDNS-GO】` 开头，没有这个标记的记录会保留。

### 导入与导出

ddns-go 的配置文件是用户主目录下的 `.ddns_go_config.yaml`，在 Docker 中位于 `/root`。导入后请检查 IPv6 地址，它读取自路由器，而不是旧设备。

导出的文件包含密钥，但不含 ddns-go 网页的登录账号。用它启动另一个 ddns-go 后，需在 30 分钟内打开网页设置账号和密码。

### 路由器自带的 DDNS

同步到路由器自带的 DDNS 时会占用 `/jffs/scripts/ddns-start`。你自己的同名脚本会先移开，关闭同步后恢复。

### 命令行

```bash
/opt/sbin/ddns-go-merlin status                # or start, stop, restart
/opt/sbin/ddns-go-merlin records               # what Remove DNS would delete
/opt/etc/init.d/S99ddns-go-merlin restart      # when the page does not respond
```

日志位于 `/opt/var/log/ddns-go-merlin.log`。

## 测试

需要 `jq`、`openssl` 和 Node.js。

```bash
scripts/build-ipk.sh
tests/run.sh
```

## 兼容性

已在 ASUS GT-AX11000 Pro（Asuswrt-Merlin 3006.102.9）上测试。

## 第三方软件

本仓库不包含第三方代码，打包生成的软件包中带有以下软件。它们的协议原文安装在 `/opt/share/ddns-go-merlin/licenses/` 中。

| 软件 | 用途 | 协议 | 原文 |
| --- | --- | --- | --- |
| [ddns-go](https://github.com/jeessy2/ddns-go) | 作者发布的程序，以及其中的 DNS 服务商列表 | MIT | `ddns-go.LICENSE` |
| 编译进 ddns-go 的组件 | Go、Go 模块，以及它自带网页的样式表 | MIT、BSD-3-Clause、Zlib、Apache-2.0 | `ddns-go-components.txt` |
| [js-yaml](https://github.com/nodeca/js-yaml) | 读写配置文件 | MIT | `js-yaml.LICENSE` |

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
