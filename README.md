# ddns-go-merlin

<p align="right">
    <strong>English</strong> | <a href="./README/README_CN.md">中文</a>
</p>

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)<br>
[![CI](https://github.com/lutianyu2001/ddns-go-merlin/actions/workflows/ci.yml/badge.svg)](https://github.com/lutianyu2001/ddns-go-merlin/actions/workflows/ci.yml)

An Entware package that runs [ddns-go](https://github.com/jeessy2/ddns-go) on an Asuswrt-Merlin router, with its
settings on a page of the router's own web interface.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Usage](#usage)
- [Testing](#testing)
- [Compatibility](#compatibility)
- [Third-Party Software](#third-party-software)
- [Disclaimer](#disclaimer)
- [License](#license)

## Overview

ddns-go keeps DNS records pointed at an address that changes. On the router it can read the public IPv4 and IPv6
addresses straight from the WAN interface. This package carries ddns-go unchanged and starts it without its own web
page, so it listens on no port. The settings are in the router's left menu, below WAN, behind the router's own login.

## Features

- IPv4 and IPv6 records, each switched on and set up in a section of its own
- Addresses read from a network interface, a web API or a command
- Several configurations side by side, for domains at different providers or accounts
- The 28 DNS providers of ddns-go 6.18.1, a callback URL for others, and webhook notifications
- Import of a ddns-go configuration from a file or the clipboard
- Removal of the DNS records and switching ddns-go off in one step, for Cloudflare
- ddns-go's status and log on the same page
- The firmware's own DDNS status follows ddns-go
- A page in Chinese or English, after the router's language

## Prerequisites

On the router:

- Asuswrt-Merlin 3004.388.9 or later, or 3006.102.3 or later, the releases that include `jq`
- **Enable JFFS custom scripts and configs** turned on, under Administration, System
- [Entware](https://github.com/Entware/Entware/wiki) on a USB disk, architecture `aarch64-3.10`

On the Linux computer that builds the package:

- `bash`, `curl`, GNU `tar` and `gzip`

## Installation

1. Build the package. This downloads ddns-go and js-yaml, checks them against the SHA-256 in `upstream.conf`, and
   writes `dist/ddns-go-merlin-<VERSION>-aarch64-3.10.ipk`:

   ```bash
   git clone https://github.com/lutianyu2001/ddns-go-merlin.git
   cd ddns-go-merlin
   scripts/build-ipk.sh
   ```

2. Copy it to the router and install it. `<ROUTER>` is the router's SSH address and `<VERSION>` the package's version:

   ```bash
   scp -O dist/ddns-go-merlin-<VERSION>-aarch64-3.10.ipk <ROUTER>:/tmp/
   ssh <ROUTER> opkg install /tmp/ddns-go-merlin-<VERSION>-aarch64-3.10.ipk
   ```

3. Reload the router's web interface. **DDNS-Go** appears in the left menu.

To remove the package:

```bash
ssh <ROUTER> opkg remove ddns-go-merlin
```

The settings stay in `/opt/etc/ddns-go-merlin/` for a later install. Delete that directory to remove them too.

*To serve the package from an opkg feed of your own, put the `.ipk` in a directory and run
`scripts/make-feed.sh <FEED_DIR>`, which writes `Packages` and `Packages.gz` there.*

## Usage

Open **DDNS-Go** in the router's left menu.

1. Under **DNS provider**, choose the provider and enter its ID and secret.
2. Under **IPv4** and **IPv6**, turn on **Enable** for the addresses to publish and list the domains. The address is
   read from a network interface by default, and the WAN interface is marked in the list.
3. Turn on **Enable ddns-go** and press **Apply**.

**Update DNS** restarts ddns-go, which compares the addresses and updates the records at once.

### Removing the DNS Records

**Remove DNS** lists the domains of the saved configurations and asks for confirmation. It then deletes their records
at the provider, turns **Enable ddns-go** off and saves that. The other settings stay, so ddns-go creates the records
again once it is enabled.

- It works with Cloudflare. The button is off while a saved configuration uses another provider.
- ddns-go does not mark its records. All A records of the domains under **IPv4** and all AAAA records of those under
  **IPv6** are deleted, also ones made by hand, unless the domain carries `?comment=`. Records of other types or names
  stay.
- When a record cannot be deleted, ddns-go stays enabled, starts again and creates the records already deleted. The
  log gives the reason.

`/opt/sbin/ddns-go-merlin records` lists the records that would be deleted and changes nothing.

### Configurations

Domains at another provider, or another account, go into a configuration of their own. Press **Add** beside
**Configuration**, and switch between configurations in the list there. A configuration with nothing entered is left
out when the settings are saved.

### Secrets and Drafts

The eye in the secret's field shows what was typed or imported there. A saved secret is never sent back to the
browser, so it cannot be shown. Leave the field empty to keep it, or type a new one to replace it.

Changes not applied yet are kept in the browser and come back after a reload, except secrets.

### Importing a ddns-go Configuration

**Import**, beside **Configuration**, reads the configuration file of a ddns-go that runs elsewhere. The file is
`.ddns_go_config.yaml`, in the home directory of the user ddns-go runs as, or in the directory mounted at `/root` when
it runs in Docker. The name starts with a dot, so a file dialog may hide it. A copy under another name works as well.

- **Choose a file** reads the file from your computer.
- **From the clipboard** reads the file's whole text after you copied it. Browsers let a page read the clipboard only
  over HTTPS. Over HTTP a field appears, and pasting into it imports the text.

The imported configurations, secrets included, and the webhook take the place of those on the page. Nothing is saved
until you press **Apply**, and **Undo** in the message brings back what was there. The file is read in the browser.
The login, language and access limit of ddns-go's own web page are not imported, since that page is not used here.

Note: an address read from a network interface is the **router's own** after the import. An interface that has no
address on the router is replaced by the WAN interface, and the message says so. Check this for IPv6, where the old
address may have been that of the machine ddns-go ran on.

### The Firmware's Own DDNS

Asuswrt-Merlin uses the host name of its own DDNS settings elsewhere, for example as the endpoint in the WireGuard
client configurations it generates. To keep that working, choose **Custom** as the server under WAN, DDNS, and enter
the host name there.

**Let the firmware's DDNS follow ddns-go** is on by default. While ddns-go is enabled, the package provides
`/jffs/scripts/ddns-start`, which reports DDNS as working while ddns-go runs. A `ddns-start` script that was already
there is kept as `/jffs/scripts/ddns-start.before-ddns-go-merlin`. It is put back when the option is turned off,
ddns-go is disabled or the package is removed.

### Command Line

| Command | Description |
| --- | --- |
| `/opt/sbin/ddns-go-merlin status` | Print whether ddns-go runs |
| `/opt/sbin/ddns-go-merlin start` | Start ddns-go, when it is enabled on the page |
| `/opt/sbin/ddns-go-merlin stop` | Stop ddns-go |
| `/opt/sbin/ddns-go-merlin restart` | Restart ddns-go |
| `/opt/sbin/ddns-go-merlin records` | List the DNS records ddns-go keeps at Cloudflare |
| `/opt/etc/init.d/S99ddns-go-merlin restart` | Mount the page again and restart ddns-go |

Run the last one when the page says that the router did not respond. If it still does, the settings may be too large
for the router's web server: remove configurations that are not needed.

| Path | Content |
| --- | --- |
| `/opt/etc/ddns-go-merlin/settings.json` | The settings, secrets included, readable by the owner alone |
| `/opt/var/log/ddns-go-merlin.log` | ddns-go's log, trimmed to its last 400 lines once it passes 128 KiB |

## Testing

```bash
scripts/build-ipk.sh
tests/run.sh
```

The tests run the backend against a fake router in a temporary directory, and read sample ddns-go configuration files
with the js-yaml the build downloaded. They need `jq`, `openssl` and Node.js, and touch no router.

## Compatibility

Tested on:

- Router: ASUS GT-AX11000 Pro, Asuswrt-Merlin 3006.102.9
  - [ddns-go](https://github.com/jeessy2/ddns-go) 6.18.1

## Third-Party Software

This repository contains no third-party code. The package built from it carries the software below. The licence texts
are installed in `/opt/share/ddns-go-merlin/licenses/`.

| Software | Used for | License | Text |
| --- | --- | --- | --- |
| [ddns-go](https://github.com/jeessy2/ddns-go) | The program, as released by its authors, and its table of DNS providers | MIT | `ddns-go.LICENSE` |
| Parts compiled into ddns-go | Go, its modules, and the style sheets of its own web page | MIT, BSD-3-Clause, Zlib, Apache-2.0 | `ddns-go-components.txt` |
| [js-yaml](https://github.com/nodeca/js-yaml) | Reading an imported configuration | MIT | `js-yaml.LICENSE` |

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
