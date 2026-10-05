# IronUpdate 🌐

[English](README.md) | [Русский](README.ru_RU.md) | [Español](README.es_ES.md) | [**<u>Deutsch</u>**](README.de_DE.md)

### IronUpdate v1.0.0 [05-OCT-2026]

IronUpdate ist ein unstoppable One-Click-Utility zur Wiederherstellung von opkg und Repositories auf GL.iNet-Routern (OpenWrt). Es findet und verbindet automatisch funktionierende Mirrors, deaktiviert tote Feeds, synchronisiert die Systemzeit und stellt die Möglichkeit zur Paketinstallation wieder her — selbst wenn der Werks-Manager vollständig versagt.

Das Projekt entstand aus einer realen Situation: Die GL.iNet-eigenen Repositories sind regelmäßig nicht erreichbar, blockiert oder liefern defekte Indizes, sodass `opkg update` und `opkg install` scheinbar grundlos aufhören zu arbeiten. IronUpdate durchläuft die GL.iNet-Mirrors und das offizielle OpenWrt-Archiv, prüft jeden Mirror durch das Herunterladen seines Index, setzt einen funktionierenden ein und merkt sich das Ergebnis für eine Stunde. Nach der Installation integriert sich das Utility in das System: `opkg` arbeitet wie gewohnt, versucht aber bei einem Fehlschlag automatisch, das Paket direkt über .ipk zu installieren.

## 🛠️ Funktionen

🧰 Feed-Reparatur — Prüfung jedes Repositories und Einsetzung eines funktionierenden Mirrors (GL.iNet ↔ OpenWrt, http ↔ https).

📦 Direkte .ipk-Installation — wenn die Standard-Installation scheitert, lädt das Utility das Paket und alle seine Abhängigkeiten selbständig aus den Mirror-Indizes herunter.

⏱️ Zeitsynchronisation — Erkennung der Zeitzone und Einstellen der Systemzeit (eine häufige Ursache für HTTPS-Fehler auf Routern).

🔓 Entfernung von Sperren — automatische Erkennung und Entfernung hängengebliebener opkg-Lockdateien mit Warten auf aktive Prozesse.

🔁 Eingebaute Wrapper — nach der Installation arbeitet `opkg` wie gewohnt, erhält aber bei einem Fehlschlag automatisch einen .ipk-Fallback.

🌍 Vier Sprachen — Oberfläche in Englisch, Russisch, Spanisch und Deutsch mit gespeicherter Wahl.

---

## 🚀 Schnellstart

Verbinden Sie sich per SSH mit dem Router und führen Sie aus:

```sh
wget -O ironupdate.sh https://raw.githubusercontent.com/cbfst/pr-ironupdate/main/ironupdate.sh && tr -d '\r' < ironupdate.sh > /tmp/.iu && mv -f /tmp/.iu ironupdate.sh && chmod +x ironupdate.sh && sh ironupdate.sh
```

Das Skript fragt nach der Sprache (Enter für Englisch), synchronisiert die Zeit, prüft die Mirrors, patcht `distfeeds.conf` und installiert sich selbst in das System. Nach Abschluss ist der Befehl `iron` dauerhaft verfügbar und `opkg` funktioniert wie gewohnt.

#### Sprachwahl bei der direkten Installation
Für eine stille Installation ohne interaktive Abfragen verwenden Sie den Flag `--lang`:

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

## 🛠️ Verwaltung über den CLI (`iron`)

Nach der Installation steht ein System-Manager zur Verfügung:

| Befehl | Beschreibung |
|---|---|
| `iron get <paket>` | Ein Paket direkt aus dem .ipk mit Abhängigkeiten herunterladen und installieren |
| `iron add <paket>` | Ein Paket über das Standard-opkg mit .ipk-Fallback bei Fehlschlag installieren |
| `iron fix` | Die Mirrors prüfen und `distfeeds.conf` reparieren |
| `iron update` | Zeit synchronisieren, Feeds reparieren und `opkg update` ausführen |
| `iron feeds` | Aktive und deaktivierte Repositories anzeigen |
| `iron unlock` | Hängengebliebene opkg-Lockdateien entfernen |
| `iron time` | Systemzeit und Zeitzone synchronisieren |
| `iron self-update` | Nach einem Update des Utilitys suchen und es installieren |
| `iron lang [en\|ru\|de\|es]` | Die Sprache der Oberfläche wechseln |
| `iron restore` | Die ursprüngliche `distfeeds.conf` aus dem Backup wiederherstellen |
| `iron uninstall` | Das Utility vollständig entfernen und das System in den Originalzustand zurückversetzen |

## 📊 Kompatibilität

| Plattform | Status |
|---|---|
| GL.iNet Firmware v3.x (OpenWrt 19.07) | Unterstützt |
| GL.iNet Firmware v4.x (OpenWrt 21.02 / 22.03) | Unterstützt (mips_24kc, aarch64, arm) |

> **Hinweis:** Das Utility verändert `/etc/opkg/distfeeds.conf` (das Original wird als `distfeeds.conf.orig` gesichert) und installiert einen Wrapper über `/bin/opkg` (das Original wird als `/bin/opkg-real` gesichert). Der Befehl `iron uninstall` versetzt alles in den Originalzustand zurück.

## 🗑️ Deinstallation

Um das Utility, den opkg-Wrapper vollständig zu entfernen und die Original-Repositories wiederherzustellen, führen Sie aus:

```sh
iron uninstall
```

## 📜 Lizenz

Das Utility wird unter der MIT-Lizenz vertrieben.

Der vollständige Lizenztext ist in der Datei [LICENSE](https://github.com/cbfst/pr-ironupdate/blob/main/LICENSE) verfügbar.

## ⚠️ Haftungsausschluss

Die Software wird „so wie sie ist“ bereitgestellt. Die Autoren haften nicht für Geräteausfälle, die durch Flash-Speicher-Verschleiß, unzureichende Stromversorgung oder fehlerhafte Modifikationen des Netzwerk-Stacks durch Dritte verursacht werden.

## 🤝 Urheberschaft

Das Projekt wird von [CyberFantomo Security Technologies](https://cbf.st) entwickelt und betreut.

## 📬 Kontakt zum Team

* **E-mail:** shop@cyberfantomo.org
* **Telegram:** [@shop_cyberfantomo](https://t.me/shop_cyberfantomo)
* **Jabber:** shop_cyberfantomo@jabb.im (OMEMO)
* **Matrix:** shop_cyberfantomo@matrix.org
* **Simplex:** https://smp18.simplex.im/a#wXfNXcP319FOFs0iz1ulw52oQ3uVxXPEiO2PrUY-YM0
* **Session:** 051d4ee58c4131ca66f81e51b7e3d763e1cbca916506d53fd9470599b92d561777
* **TOX:** 76AFEEA3D27E7313E9E8F1B20EB07331B7988A5A6FFFDAC55573E5B938A2C91635C99EE33E16

---

## ☕ Projekt unterstützen

Wenn unsere Arbeit Ihnen Zeit gespart hat, können Sie das Team unterstützen:

* **BTC:** `37tNE18Qinzkyg6LQTMDoTGysgQ2QajsJp`
* **XMR:** `89aWEzwwfLJU6SnsNn9MUhQiztdUSPKYjC5TJKrWEAE12RmnNnaegh8jQrmnsynGpXBEqEZAQjGEFPkpF4eJ9xh7LjhnQr3`
* **USDT TRC-20:** `TVRfnu7rXCCXe1SyJbeRTCC19a1aptsTEx`
* **TRX:** `TPedCSDS3iKL1PvLqMztGW6axyHQjzNWJR`
* **LTC:** `LQjhe4FWJ3SpHjaLPLz4sq8ppe7ghJbWjT`
* **Gram (ex-TON):** `UQBtB-0ltjdw11y8S2oXKXGqIBDSbXIc8LbxO7LKHn_goJUn`

---

## 🔄 Verwandte Repositories

- [AutoExtroot](https://codeberg.org/cbfst/pr-tools/src/branch/main#autoextroot) — unstoppable One-Click-Extroot-Installer für OpenWrt-Router. Erweitert den verfügbaren Systemspeicher des Routers per USB-Stick oder microSD.
- [PassWall v1 Xray Auto-Installer](https://codeberg.org/cbfst/pr-passwall) — automatischer Installer eines verifizierten PassWall-v1-Stacks für schwache GL.iNet / OpenWrt-Router.