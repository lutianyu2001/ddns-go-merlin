# ddns-go-merlin

<p align="right">
    <strong>English</strong> | <a href="./README/README_CN.md">中文</a>
</p>

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)
[![Release](https://img.shields.io/github/v/release/lutianyu2001/ddns-go-merlin)](https://github.com/lutianyu2001/ddns-go-merlin/releases/latest)<br>
[![CI](https://github.com/lutianyu2001/ddns-go-merlin/actions/workflows/ci.yml/badge.svg)](https://github.com/lutianyu2001/ddns-go-merlin/actions/workflows/ci.yml)

Run [ddns-go](https://github.com/jeessy2/ddns-go) on an Asuswrt-Merlin router, from the router's own web interface.

<p align="center">
  <img alt="The DDNS-Go page" src="./docs/page.png" width="500">
</p>

## Table of Contents

- [Features](#features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Usage](#usage)
- [Testing](#testing)
- [Compatibility](#compatibility)
- [Third-Party Software](#third-party-software)
- [Disclaimer](#disclaimer)
- [License](#license)

## Features

- IPv4 and IPv6, read straight from the WAN interface
- 28 DNS providers, callback and webhook
- Several providers or accounts at once
- Import and export of ddns-go's own configuration file
- Removal of the records ddns-go created (Cloudflare)
- Integration with the firmware's own DDNS
- Native page in the Asuswrt-Merlin web interface
- English and Chinese

## Prerequisites

- Asuswrt-Merlin 3004.388.9 or 3006.102.3, or later
- [Entware](https://github.com/Entware/Entware/wiki), `aarch64-3.10` or `armv7-3.2`
- **Enable JFFS custom scripts and configs**, under Administration, System

## Installation

On the router, over SSH:

```bash
echo 'src/gz ddns-go-merlin https://github.com/lutianyu2001/ddns-go-merlin/releases/latest/download' >> /opt/etc/opkg.conf
opkg update
opkg install ddns-go-merlin
```

Upgrade:

```bash
opkg update
opkg upgrade ddns-go-merlin
```

Uninstall:

```bash
opkg remove ddns-go-merlin
sed -i '/ddns-go-merlin/d' /opt/etc/opkg.conf
```

This also deletes the settings. [Export them](#importing-and-exporting) first if you want to keep them.

### Building from Source

On Linux, writes the package to `dist/`:

```bash
git clone https://github.com/lutianyu2001/ddns-go-merlin.git
cd ddns-go-merlin
scripts/build-ipk.sh
```

## Usage

Open **DDNS-Go** in the router's left menu.

### Removing the DNS Records

**Remove DNS** switches ddns-go off and deletes the records it created at Cloudflare. Their comment starts with
`【DDNS-GO】`. Records without this mark are kept.

### Importing and Exporting

The configuration of another ddns-go is `.ddns_go_config.yaml` in the home directory of its user, `/root` in Docker.
After the import, check the IPv6 address: it is read on the router, not on the old device.

An exported file holds your secrets but no login for ddns-go's web page. Another ddns-go started with it asks you to
set one, within 30 minutes of its start.

### The Firmware's DDNS

The firmware's DDNS follows ddns-go through `/jffs/scripts/ddns-start`. A script of yours with that name is set aside,
and put back when you turn this off.

### Command Line

```bash
/opt/sbin/ddns-go-merlin status                # or start, stop, restart
/opt/sbin/ddns-go-merlin records               # what Remove DNS would delete
/opt/etc/init.d/S99ddns-go-merlin restart      # when the page does not respond
```

The log is `/opt/var/log/ddns-go-merlin.log`.

## Testing

Needs `jq`, `openssl` and Node.js.

```bash
scripts/build-ipk.sh
tests/run.sh
```

## Compatibility

Tested on an ASUS GT-AX11000 Pro with Asuswrt-Merlin 3006.102.9.

## Third-Party Software

This repository contains no third-party code. The package built from it carries the software below. The licence texts
are installed in `/opt/share/ddns-go-merlin/licenses/`.

| Software | Used for | License | Text |
| --- | --- | --- | --- |
| [ddns-go](https://github.com/jeessy2/ddns-go) | The program, as released by its authors, and its table of DNS providers | MIT | `ddns-go.LICENSE` |
| Parts compiled into ddns-go | Go, its modules, and the style sheets of its own web page | MIT, BSD-3-Clause, Zlib, Apache-2.0 | `ddns-go-components.txt` |
| [js-yaml](https://github.com/nodeca/js-yaml) | Reading and writing configuration files | MIT | `js-yaml.LICENSE` |

`upstream.conf` lists every version with its SHA-256. The build stops when the parts found in the ddns-go program
differ from that list.

## Disclaimer

This project is not affiliated with, endorsed by, or sponsored by ddns-go or its maintainers. "ddns-go" refers to the software developed by jeessy2 (https://github.com/jeessy2/ddns-go) and is referenced here solely for descriptive purposes.

This project is not affiliated with, endorsed by, or sponsored by Asuswrt-Merlin or its maintainers. "Asuswrt-Merlin" refers to the software developed by Eric Sauvageau (https://github.com/RMerl/asuswrt-merlin.ng) and is referenced here solely for descriptive purposes.

This project is not affiliated with, endorsed by, or sponsored by ASUSTeK Computer Inc. "ASUS" is a trademark of ASUSTeK Computer Inc. and is referenced here solely for descriptive purposes.

## License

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
