# IronUpdate 🌐

[English](README.md) | [**<u>Русский</u>**](README.ru_RU.md) | [Español](README.es_ES.md) | [Deutsch](README.de_DE.md)

### IronUpdate v1.0.0 [05-OCT-2026]

IronUpdate — отказоустойчивая one-click утилита для восстановления работы opkg и репозиториев на роутерах GL.iNet (OpenWrt). Она автоматически находит и подключает рабочие зеркала, отключает мёртвые фиды, синхронизирует системное время и возвращает возможность устанавливать пакеты даже тогда, когда штатный менеджер полностью отказал.

Проект создавался под реальную практику: фирменные репозитории GL.iNet регулярно недоступны, заблокированы или отдают битые индексы, из-за чего `opkg update` и `opkg install` перестают работать на ровном месте. IronUpdate перебирает зеркала GL.iNet и официального архива OpenWrt, проверяет каждое скачиванием индекса, подставляет рабочее и запоминает результат на час. После установки утилита встраивается в систему: `opkg` продолжает работать как обычно, но при сбое автоматически пытается установить пакет напрямую через .ipk.

## 🛠️ Возможности

🧰 Починка фидов — проверка каждого репозитория и подстановка рабочего зеркала (GL.iNet ↔ OpenWrt, http ↔ https).

📦 Прямая установка .ipk — при отказе штатной установки утилита сама скачивает пакет и все его зависимости из индексов зеркал.

⏱️ Синхронизация времени — определение часового пояса и выставление системного времени (частая причина ошибок HTTPS на роутерах).

🔓 Снятие блокировок — автоматическое обнаружение и удаление зависших lock-файлов opkg с ожиданием активных процессов.

🔁 Встраиваемая обёртка — после установки `opkg` работает как обычно, но при сбое получает .ipk-fallback автоматически.

🌍 Четыре языка — интерфейс на русском, английском, испанском и немецком с запоминанием выбора.

---

## 🚀 Быстрый старт

Подключитесь к роутеру по SSH и выполните:

```sh
wget -O ironupdate.sh https://raw.githubusercontent.com/cbfst/pr-ironupdate/main/ironupdate.sh && tr -d '\r' < ironupdate.sh > /tmp/.iu && mv -f /tmp/.iu ironupdate.sh && chmod +x ironupdate.sh && sh ironupdate.sh
```

Скрипт запросит язык (Enter — английский), синхронизирует время, проверит зеркала, пропатчит `distfeeds.conf` и установит себя в систему. После завершения команда `iron` доступна постоянно, а `opkg` работает как обычно.

#### Выбор языка при прямой установке
Для тихой установки без интерактивных запросов используйте флаг `--lang`:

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

## 🛠️ Управление через CLI (`iron`)

После установки доступен системный менеджер:

| Команда | Описание |
|---|---|
| `iron get <пакет>` | Скачать и установить пакет напрямую из .ipk с зависимостями |
| `iron add <пакет>` | Установить пакет штатным opkg с .ipk-fallback при сбое |
| `iron fix` | Проверить зеркала и починить `distfeeds.conf` |
| `iron update` | Синхронизировать время, починить фиды и выполнить `opkg update` |
| `iron feeds` | Показать активные и отключённые репозитории |
| `iron unlock` | Удалить зависшие lock-файлы opkg |
| `iron time` | Синхронизировать системное время и часовой пояс |
| `iron self-update` | Проверить и установить обновление самой утилиты |
| `iron lang [en\|ru\|de\|es]` | Сменить язык интерфейса |
| `iron restore` | Восстановить оригинальный `distfeeds.conf` из резервной копии |
| `iron uninstall` | Полностью удалить утилиту и вернуть систему в исходное состояние |

## 📊 Совместимость

| Платформа | Статус |
|---|---|
| GL.iNet Firmware v3.x (OpenWrt 19.07) | Поддерживается |
| GL.iNet Firmware v4.x (OpenWrt 21.02 / 22.03) | Поддерживается (mips_24kc, aarch64, arm) |

> **Примечание:** утилита изменяет `/etc/opkg/distfeeds.conf` (оригинал сохраняется в `distfeeds.conf.orig`) и устанавливает обёртку над `/bin/opkg` (оригинал сохраняется как `/bin/opkg-real`). Команда `iron uninstall` возвращает всё в исходное состояние.

## 🗑️ Удаление

Для полного удаления утилиты, обёртки opkg и восстановления исходных репозиториев выполните:

```sh
iron uninstall
```

## 📜 Лицензия

Утилита распространяется под лицензией MIT.

Полный текст лицензии — в файле [LICENSE](https://github.com/cbfst/pr-ironupdate/blob/main/LICENSE).

## ⚠️ Отказ от ответственности

Программное обеспечение предоставляется «как есть». Авторы не несут ответственности за сбои в работе оборудования, вызванные аппаратным износом flash-памяти, нехваткой питания или некорректными сторонними модификациями сетевого стека.

## 🤝 Авторство

Проект разработан и поддерживается [CyberFantomo Security Technologies](https://cbf.st).

## 📬 Связь с командой

* **E-mail:** shop@cyberfantomo.org
* **Telegram:** [@shop_cyberfantomo](https://t.me/shop_cyberfantomo)
* **Jabber:** shop_cyberfantomo@jabb.im (OMEMO)
* **Matrix:** shop_cyberfantomo@matrix.org
* **Simplex:** https://smp18.simplex.im/a#wXfNXcP319FOFs0iz1ulw52oQ3uVxXPEiO2PrUY-YM0
* **Session:** 051d4ee58c4131ca66f81e51b7e3d763e1cbca916506d53fd9470599b92d561777
* **TOX:** 76AFEEA3D27E7313E9E8F1B20EB07331B7988A5A6FFFDAC55573E5B938A2C91635C99EE33E16

---

## ☕ Поддержать проект

Если наработки и технические решения CyberFantomo оказались полезны, сэкономили ваше время или помогли успешно реализовать ваши задачи, вы можете поддержать команду и внести вклад в развитие наших проектов:

* **BTC:** `37tNE18Qinzkyg6LQTMDoTGysgQ2QajsJp`
* **XMR:** `89aWEzwwfLJU6SnsNn9MUhQiztdUSPKYjC5TJKrWEAE12RmnNnaegh8jQrmnsynGpXBEqEZAQjGEFPkpF4eJ9xh7LjhnQr3`
* **USDT TRC-20:** `TVRfnu7rXCCXe1SyJbeRTCC19a1aptsTEx`
* **TRX:** `TPedCSDS3iKL1PvLqMztGW6axyHQjzNWJR`
* **LTC:** `LQjhe4FWJ3SpHjaLPLz4sq8ppe7ghJbWjT`
* **Gram (ex-TON):** `UQBtB-0ltjdw11y8S2oXKXGqIBDSbXIc8LbxO7LKHn_goJUn`

---

## 🔄 Связанные репозитории

- [AutoExtroot](https://codeberg.org/cbfst/pr-tools/src/branch/main#autoextroot) — unstoppable one-click установщик extroot для роутеров OpenWrt. Расширяет доступную системную память роутера за счёт USB-накопителя или microSD.
- [PassWall v1 Xray Auto-Installer](https://codeberg.org/cbfst/pr-passwall) — автоматический установщик проверенного стека PassWall v1 для маломощных роутеров GL.iNet / OpenWrt.