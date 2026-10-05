# IronUpdate 🌐

[**<u>English</u>**](README.md) | [Русский](README.ru_RU.md) | [Español](README.es_ES.md) | [Deutsch](README.de_DE.md)

### IronUpdate v1.0.0 [05-OCT-2026]

IronUpdate is an unstoppable one-click utility for recovering opkg and repositories on GL.iNet (OpenWrt) routers. It automatically finds and connects working mirrors, disables dead feeds, synchronizes the system time, and restores the ability to install packages even when the stock manager has completely failed.

The project was built for a real-world situation: GL.iNet's own repositories are regularly unreachable, blocked, or serve broken indexes, so `opkg update` and `opkg install` stop working out of the blue. IronUpdate iterates over GL.iNet and official OpenWrt archive mirrors, verifies each one by downloading its index, substitutes a working one, and caches the result for an hour. After installation the utility integrates into the system: `opkg` keeps working as usual, but on failure it automatically tries to install the package directly via .ipk.

## 🛠️ Features

🧰 Feed repair — checking every repository and substituting a working mirror (GL.iNet ↔ OpenWrt, http ↔ https).

📦 Direct .ipk installation — when the stock install fails, the utility downloads the package and all of its dependencies from mirror indexes on its own.

⏱️ Time synchronization — detecting the time zone and setting the system time (a common cause of HTTPS errors on routers).

🔓 Lock removal — automatic detection and removal of stuck opkg lock files, with waiting for active processes.

🔁 Built-in wrapper — after installation `opkg` works as usual, but gets a .ipk fallback automatically on failure.

🌍 Four languages — an interface in English, Russian, Spanish, and German with the choice remembered.

---

## 🚀 Quick Start

Connect to the router over SSH and run:

```sh
wget -O ironupdate.sh https://raw.githubusercontent.com/cbfst/pr-ironupdate/main/ironupdate.sh && tr -d '\r' < ironupdate.sh > /tmp/.iu && mv -f /tmp/.iu ironupdate.sh && chmod +x ironupdate.sh && sh ironupdate.sh
```

The script will ask for a language (Enter for English), synchronize the time, check the mirrors, patch `distfeeds.conf`, and install itself into the system. When finished, the `iron` command is permanently available and `opkg` works as usual.

#### Choosing a language for direct installation
For a silent installation without interactive prompts, use the `--lang` flag:

```sh
/tmp/ironupdate.sh --lang=ru # Русский
```
```sh
/tmp/ironupdate.sh --lang=en # English
```
```sh
/tmp/ironupdate.sh --lang=es # Español
```
```sh
/tmp/ironupdate.sh --lang=de # Deutsch
```

---

## 🛠️ CLI Management (`iron`)

After installation, a system manager is available:

| Command | Description |
|---|---|
| `iron get <pkg>` | Download and install a package directly from .ipk with dependencies |
| `iron add <pkg>` | Install a package via stock opkg with a .ipk fallback on failure |
| `iron fix` | Check the mirrors and repair `distfeeds.conf` |
| `iron update` | Synchronize time, repair feeds, and run `opkg update` |
| `iron feeds` | Show active and disabled repositories |
| `iron unlock` | Remove stuck opkg lock files |
| `iron time` | Synchronize system time and time zone |
| `iron self-update` | Check for and install an update of the utility itself |
| `iron lang [en\|ru\|de\|es]` | Change the interface language |
| `iron restore` | Restore the original `distfeeds.conf` from the backup |
| `iron uninstall` | Completely remove the utility and return the system to its original state |

## 📊 Compatibility

| Platform | Status |
|---|---|
| GL.iNet Firmware v3.x (OpenWrt 19.07) | Supported |
| GL.iNet Firmware v4.x (OpenWrt 21.02 / 22.03) | Supported (mips_24kc, aarch64, arm) |

> **Note:** the utility modifies `/etc/opkg/distfeeds.conf` (the original is saved as `distfeeds.conf.orig`) and installs a wrapper over `/bin/opkg` (the original is saved as `/bin/opkg-real`). The `iron uninstall` command returns everything to its original state.

## 🗑️ Uninstallation

To completely remove the utility, the opkg wrapper, and restore the original repositories, run:

```sh
iron uninstall
```

## 📜 License

The utility is distributed under the MIT license.

The full license text is available in the [LICENSE](https://github.com/cbfst/pr-ironupdate/blob/main/LICENSE) file.

## ⚠️ Disclaimer

The software is provided "as is". The authors are not liable for equipment failures caused by flash-memory wear, insufficient power supply, or incorrect third-party modifications of the network stack.

## 🤝 Credits

The project is developed and maintained by [CyberFantomo Security Technologies](https://cbf.st).

## 📬 Contact the Team

* **E-mail:** shop@cyberfantomo.org
* **Telegram:** [@shop_cyberfantomo](https://t.me/shop_cyberfantomo)
* **Jabber:** shop_cyberfantomo@jabb.im (OMEMO)
* **Matrix:** shop_cyberfantomo@matrix.org
* **Simplex:** https://smp18.simplex.im/a#wXfNXcP319FOFs0iz1ulw52oQ3uVxXPEiO2PrUY-YM0
* **Session:** 051d4ee58c4131ca66f81e51b7e3d763e1cbca916506d53fd9470599b92d561777
* **TOX:** 76AFEEA3D27E7313E9E8F1B20EB07331B7988A5A6FFFDAC55573E5B938A2C91635C99EE33E16

---

## ☕ Support the project

If our work saved you time or helped you ship something useful, you can support the team:

* **BTC:** `37tNE18Qinzkyg6LQTMDoTGysgQ2QajsJp`
* **XMR:** `89aWEzwwfLJU6SnsNn9MUhQiztdUSPKYjC5TJKrWEAE12RmnNnaegh8jQrmnsynGpXBEqEZAQjGEFPkpF4eJ9xh7LjhnQr3`
* **USDT TRC-20:** `TVRfnu7rXCCXe1SyJbeRTCC19a1aptsTEx`
* **TRX:** `TPedCSDS3iKL1PvLqMztGW6axyHQjzNWJR`
* **LTC:** `LQjhe4FWJ3SpHjaLPLz4sq8ppe7ghJbWjT`
* **Gram (ex-TON):** `UQBtB-0ltjdw11y8S2oXKXGqIBDSbXIc8LbxO7LKHn_goJUn`

---

## 🔄 Related Repositories

- [AutoExtroot](https://codeberg.org/cbfst/pr-tools/src/branch/main#autoextroot) — an unstoppable one-click extroot installer for OpenWrt routers. It expands the router's available system storage using a USB drive or microSD.
- [PassWall v1 Xray Auto-Installer](https://codeberg.org/cbfst/pr-passwall) — an automatic installer of a verified PassWall v1 stack for low-power GL.iNet / OpenWrt routers.