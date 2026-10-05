# IronUpdate 🌐

[English](README.md) | [Русский](README.ru_RU.md) | [**<u>Español</u>**](README.es_ES.md) | [Deutsch](README.de_DE.md)

### IronUpdate v1.0.0 [05-OCT-2026]

IronUpdate es una utilidad one-click unstoppable para recuperar opkg y los repositorios en routers GL.iNet (OpenWrt). Encuentra y conecta automáticamente espejos funcionales, desactiva los feeds muertos, sincroniza la hora del sistema y devuelve la posibilidad de instalar paquetes incluso cuando el gestor de fábrica ha fallado por completo.

El proyecto nació de una situación real: los repositorios propios de GL.iNet están con frecuencia inaccesibles, bloqueados o entregan índices rotos, por lo que `opkg update` y `opkg install` dejan de funcionar sin motivo aparente. IronUpdate recorre los espejos de GL.iNet y del archivo oficial de OpenWrt, verifica cada uno descargando su índice, sustituye uno funcional y memoriza el resultado durante una hora. Tras la instalación, la utilidad se integra en el sistema: `opkg` sigue funcionando con normalidad, pero ante un fallo intenta instalar el paquete directamente vía .ipk de forma automática.

## 🛠️ Funcionalidades

🧰 Reparación de feeds — comprobación de cada repositorio y sustitución por un espejo funcional (GL.iNet ↔ OpenWrt, http ↔ https).

📦 Instalación directa de .ipk — cuando la instalación estándar falla, la utilidad descarga por sí sola el paquete y todas sus dependencias desde los índices de los espejos.

⏱️ Sincronización de hora — detección de la zona horaria y ajuste de la hora del sistema (una causa frecuente de errores HTTPS en routers).

🔓 Eliminación de bloqueos — detección y eliminación automáticas de los lock-files de opkg bloqueados, con espera de los procesos activos.

🔁 Envoltorio integrado — tras la instalación `opkg` funciona como siempre, pero ante un fallo recibe un .ipk-fallback automáticamente.

🌍 Cuatro idiomas — interfaz en español, ruso, inglés y alemán con memorización de la elección.

---

## 🚀 Inicio rápido

Conéctese al router por SSH y ejecute:

```sh
wget -O ironupdate.sh https://raw.githubusercontent.com/cbfst/pr-ironupdate/main/ironupdate.sh && tr -d '\r' < ironupdate.sh > /tmp/.iu && mv -f /tmp/.iu ironupdate.sh && chmod +x ironupdate.sh && sh ironupdate.sh
```

El script pedirá el idioma (Enter para inglés), sincronizará la hora, comprobará los espejos, aplicará el parche a `distfeeds.conf` y se instalará en el sistema. Al terminar, el comando `iron` queda disponible permanentemente y `opkg` funciona con normalidad.

#### Selección de idioma en la instalación directa
Para una instalación silenciosa sin solicitudes interactivas, utilice el flag `--lang`:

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

## 🛠️ Gestión mediante CLI (`iron`)

Tras la instalación estará disponible un gestor del sistema:

| Comando | Descripción |
|---|---|
| `iron get <paquete>` | Descargar e instalar un paquete directamente desde .ipk con sus dependencias |
| `iron add <paquete>` | Instalar un paquete mediante opkg estándar con .ipk-fallback ante un fallo |
| `iron fix` | Comprobar los espejos y reparar `distfeeds.conf` |
| `iron update` | Sincronizar la hora, reparar los feeds y ejecutar `opkg update` |
| `iron feeds` | Mostrar los repositorios activos y desactivados |
| `iron unlock` | Eliminar los lock-files de opkg bloqueados |
| `iron time` | Sincronizar la hora del sistema y la zona horaria |
| `iron self-update` | Comprobar e instalar una actualización de la propia utilidad |
| `iron lang [en\|ru\|de\|es]` | Cambiar el idioma de la interfaz |
| `iron restore` | Restaurar el `distfeeds.conf` original desde la copia de seguridad |
| `iron uninstall` | Eliminar por completo la utilidad y devolver el sistema a su estado original |

## 📊 Compatibilidad

| Plataforma | Estado |
|---|---|
| GL.iNet Firmware v3.x (OpenWrt 19.07) | Compatible |
| GL.iNet Firmware v4.x (OpenWrt 21.02 / 22.03) | Compatible (mips_24kc, aarch64, arm) |

> **Nota:** la utilidad modifica `/etc/opkg/distfeeds.conf` (el original se guarda como `distfeeds.conf.orig`) e instala un envoltorio sobre `/bin/opkg` (el original se guarda como `/bin/opkg-real`). El comando `iron uninstall` devuelve todo a su estado original.

## 🗑️ Desinstalación

Para eliminar por completo la utilidad, el envoltorio de opkg y restaurar los repositorios originales, ejecute:

```sh
iron uninstall
```

## 📜 Licencia

La utilidad se distribuye bajo la licencia MIT.

El texto completo de la licencia está disponible en el archivo [LICENSE](https://github.com/cbfst/pr-ironupdate/blob/main/LICENSE).

## ⚠️ Aviso de responsabilidad

El software se proporciona «tal cual». Los autores no se hacen responsables de fallos del equipo causados por el desgaste de la memoria flash, un suministro de energía insuficiente o modificaciones incorrectas del stack de red por parte de terceros.

## 🤝 Autoría

El proyecto está desarrollado y mantenido por [CyberFantomo Security Technologies](https://cbf.st).

## 📬 Contacto con el equipo

* **E-mail:** shop@cyberfantomo.org
* **Telegram:** [@shop_cyberfantomo](https://t.me/shop_cyberfantomo)
* **Jabber:** shop_cyberfantomo@jabb.im (OMEMO)
* **Matrix:** shop_cyberfantomo@matrix.org
* **Simplex:** https://smp18.simplex.im/a#wXfNXcP319FOFs0iz1ulw52oQ3uVxXPEiO2PrUY-YM0
* **Session:** 051d4ee58c4131ca66f81e51b7e3d763e1cbca916506d53fd9470599b92d561777
* **TOX:** 76AFEEA3D27E7313E9E8F1B20EB07331B7988A5A6FFFDAC55573E5B938A2C91635C99EE33E16

---

## ☕ Apoyar el proyecto

Si nuestro trabajo le ahorró tiempo o le ayudó, puede apoyar al equipo:

* **BTC:** `37tNE18Qinzkyg6LQTMDoTGysgQ2QajsJp`
* **XMR:** `89aWEzwwfLJU6SnsNn9MUhQiztdUSPKYjC5TJKrWEAE12RmnNnaegh8jQrmnsynGpXBEqEZAQjGEFPkpF4eJ9xh7LjhnQr3`
* **USDT TRC-20:** `TVRfnu7rXCCXe1SyJbeRTCC19a1aptsTEx`
* **TRX:** `TPedCSDS3iKL1PvLqMztGW6axyHQjzNWJR`
* **LTC:** `LQjhe4FWJ3SpHjaLPLz4sq8ppe7ghJbWjT`
* **Gram (ex-TON):** `UQBtB-0ltjdw11y8S2oXKXGqIBDSbXIc8LbxO7LKHn_goJUn`

---

## 🔄 Repositorios relacionados

- [AutoExtroot](https://codeberg.org/cbfst/pr-tools/src/branch/main#autoextroot) — instalador one-click unstoppable de extroot para routers OpenWrt. Amplía el almacenamiento del sistema disponible en el router mediante una memoria USB o microSD.
- [PassWall v1 Xray Auto-Installer](https://codeberg.org/cbfst/pr-passwall) — instalador automático de un stack PassWall v1 verificado para routers GL.iNet / OpenWrt de baja potencia.