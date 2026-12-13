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
- 可以一次移除域名解析并关闭 ddns-go，支持 Cloudflare
- 在同一个页面查看 ddns-go 的运行状态和日志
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

在路由器左侧菜单中打开 **DDNS-Go**。

1. 在 **DNS 服务商** 中选择服务商，填写它的 ID 和密钥。
2. 在 **IPv4** 和 **IPv6** 中，为需要解析的地址打开 **启用**，并填写域名。默认通过网卡获取 IP，列表中会标出 WAN 口。
3. 打开 **启用 ddns-go**，点击 **应用本页面设置**。

点击 **更新域名解析** 会重启 ddns-go，让它马上比对 IP 并更新解析记录。

### 移除域名解析

点击 **移除域名解析** 后，页面会列出已保存的配置中的域名，请你确认。确认后会在服务商处删除这些域名的解析记录，关闭 **启用 ddns-go** 并自动保存。其他设置会保留，重新启用后 ddns-go 会再次创建这些记录。

- 目前支持 Cloudflare。已保存的配置中有其他服务商时，按钮不可用。
- ddns-go 不会给自己的记录做标记，所以 **IPv4** 中域名的全部 A 记录和 **IPv6** 中域名的全部 AAAA 记录都会删除，包括手动添加的。域名带有 `?comment=` 时，只删除备注相符的记录。其他类型和其他域名的记录不受影响。
- 有记录无法删除时，ddns-go 会保持启用并重新启动，已经删除的记录也会重新创建。原因可以在日志中查看。

运行 `/opt/sbin/ddns-go-merlin records` 可以查看将要删除的记录，不会做任何修改。

### 多份配置

域名在另一家服务商或另一个账号下时，需要单独建一份配置。点击 **配置切换** 旁的 **添加** 新建配置，在列表中切换。保存时会自动去掉没有填写任何内容的配置。

### 密钥和未应用的修改

点击密钥输入框中的眼睛图标，可以查看刚填写或导入的密钥。已保存的密钥不会再发回浏览器，所以无法查看。输入框留空表示不修改，填写新的密钥则会替换原来的。

未应用的修改会保存在浏览器中，刷新页面后会自动恢复，但密钥需要重新填写。

### 导入 ddns-go 的配置

点击 **配置切换** 旁的 **导入配置**，可以导入在别处运行的 ddns-go 的配置文件。文件名是 `.ddns_go_config.yaml`，位于运行 ddns-go 的用户的主目录中。用 Docker 运行时，它位于挂载到 `/root` 的目录中。文件名以点开头，选择文件的窗口可能不显示它，复制一份并改名后同样可以导入。

- **选择文件**：从电脑上读取文件。
- **从剪贴板导入**：先复制文件的全部内容，再点击这个按钮。浏览器只允许 HTTPS 页面读取剪贴板，用 HTTP 打开时会出现一个输入框，粘贴进去就会导入。

导入的配置（包括密钥）和 Webhook 会替换页面上原有的内容。点击 **应用本页面设置** 之前不会保存，点击提示中的 **撤销** 可以恢复原来的内容。文件只在浏览器中读取。ddns-go 自带网页的登录信息、语言和访问限制不会导入，因为这里用不到那个网页。

注意：导入之后，通过网卡获取的是**路由器自己的** IP。如果路由器无法通过配置中的网卡获取 IP，会改用 WAN 口并给出提示。IPv6 尤其需要检查，因为原来的地址可能属于之前运行 ddns-go 的那台设备。

### 路由器自带的 DDNS

Asuswrt-Merlin 的其他功能会用到自带 DDNS 中的主机名，例如生成 WireGuard 客户端配置时用它作为服务器地址。要让这些功能正常工作，请在“外部网络(WAN) - DDNS”中将服务器设为 **Custom**，并填写主机名。

**同步到路由器自带的 DDNS** 默认开启。启用 ddns-go 后，软件包会接管 `/jffs/scripts/ddns-start`，在 ddns-go 运行时告诉固件 DDNS 工作正常。如果原来已有 `ddns-start` 脚本，它会另存为 `/jffs/scripts/ddns-start.before-ddns-go-merlin`。关闭这个选项、停用 ddns-go 或卸载软件包时，会恢复原来的脚本。

### 命令行

| 命令 | 说明 |
| --- | --- |
| `/opt/sbin/ddns-go-merlin status` | 显示 ddns-go 是否在运行 |
| `/opt/sbin/ddns-go-merlin start` | 启动 ddns-go，需要先在页面上启用 |
| `/opt/sbin/ddns-go-merlin stop` | 停止 ddns-go |
| `/opt/sbin/ddns-go-merlin restart` | 重启 ddns-go |
| `/opt/sbin/ddns-go-merlin records` | 列出 ddns-go 在 Cloudflare 上维护的解析记录 |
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
