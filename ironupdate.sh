#!/bin/sh

set -u

VERSION="1.0.0"
VERSION_DATE="05-OCT-2026"
UPDATE_URL="https://raw.githubusercontent.com/cbfst/pr-ironupdate/main/ironupdate.sh"

RED_BG='\033[41;37;1m'
GREEN='\033[32m'
BLUE='\033[34m'
YELLOW='\033[33m'
RESET='\033[0m'

FEEDS="/etc/opkg/distfeeds.conf"
ORIG="$FEEDS.orig"
REAL="/bin/opkg-real"
SELF="/usr/sbin/ironupdate"
LINK="/usr/sbin/iron"
LOG="/tmp/ironupdate.log"
CACHE="/tmp/.iron-feeds-ok"
CONF="/etc/ironupdate.conf"
TTL=3600
IPKDIR="/tmp/iron-ipk"
TMPGZ="/tmp/.iron.gz.$$"
LOCKS="/var/lock/opkg.lock /usr/lib/opkg/lock"

GL_HOSTS="https://fw.gl-inet.com http://fw.gl-inet.com
https://fw.gl-inet.cn http://fw.gl-inet.cn"

OW_HOSTS="http://archive.openwrt.org https://archive.openwrt.org
http://downloads.openwrt.org https://downloads.openwrt.org
http://mirror.netcologne.de/openwrt https://mirror.nju.edu.cn/openwrt"

# === Языковые словари ===
lang_en() {
    CUR_LANG="en"
    T_BANNER_DESC="CyberFantomo Security Technologies :: IronUpdate"
    T_OK="OK"
    T_ERR="ERROR"
    T_INFO="..."
    T_PICK_MIRRORS="Selecting working mirrors"
    T_FEED_DEAD="Feed %s unavailable, disabled"
    T_FEED_OK="%s -> %s"
    T_FALLBACK_OW="Applying fallback OpenWrt %s / %s feeds"
    T_FEEDS_SUMMARY="Working feeds: %s, disabled: %s"
    T_FEEDS_NONE="No working feeds found (details in %s)"
    T_TIME_SYNC="Synchronizing time and timezone"
    T_TIME_OK="Time synced: %s"
    T_LOCK_WAIT="opkg is running (PID: %s), waiting up to 90s..."
    T_LOCK_BUSY="opkg did not finish. Check: ps w | grep opkg"
    T_LOCK_REMOVED="Removed stale lock: %s"
    T_SEARCH_OW="Searching for mirror OpenWrt %s / %s"
    T_MIRROR_OW="Mirror: %s"
    T_INDEX_FAIL="Failed to download any package index"
    T_INDEX_READY="Index compiled: %s packages"
    T_NOT_IN_INDEX="Not found in index: %s"
    T_ALREADY_INST="Everything requested is already installed"
    T_DOWNLOADING="Downloading: %s"
    T_DOWNLOAD_FAIL="Download failed: %s"
    T_NO_FILES="No package files downloaded"
    T_INST_OK="Installation complete"
    T_RETRY_FORCE="Retrying with --force-depends --force-overwrite"
    T_SAVING_OPKG="Saving original opkg binary"
    T_OPKG_SAVED="Saved as %s"
    T_OPKG_BROKEN="%s binary is broken"
    T_CMD_READY="Command 'iron' is available"
    T_WRAP_READY="opkg wrapper installed"
    T_DONE="Ready. Regular commands: opkg update / opkg install <PKG>"
    T_DIRECT_HINT="If package failed to install: iron get <PKG>"
    T_ALREADY_INSTALLED="IronUpdate is already installed (v%s)."
    T_UPDATED_BINARY="Updated executable file: %s"
    T_REVERTED="System restored to original state"
    T_FEEDS_RESTORED="Original distfeeds.conf restored"
    T_NO_BACKUP="Backup %s not found"
    T_LANG_SAVED="Language saved: English"
    T_LANG_PROMPT="Select language / Выберите язык / Sprache / Idioma:"
    T_USAGE_TITLE="Commands:"
    T_UPD_CHECK="Checking for IronUpdate updates..."
    T_UPD_ERR="Failed to fetch update from repository"
    T_UPD_LATEST="You are using the latest version (%s). No update required."
    T_UPD_AVAIL="Update available: %s -> %s"
    T_UPD_CONFIRM="Do you want to update IronUpdate now? (y/n) [y]: "
    T_UPD_CANCEL="Update cancelled"
    T_UPD_APPLY="Updating to %s..."
    T_UPD_DONE="IronUpdate successfully updated to version %s"
}

lang_ru() {
    CUR_LANG="ru"
    T_BANNER_DESC="CyberFantomo Security Technologies :: IronUpdate"
    T_OK="OK"
    T_ERR="ОШИБКА"
    T_INFO="..."
    T_PICK_MIRRORS="Подбор рабочих зеркал"
    T_FEED_DEAD="Фид %s недоступен, отключён"
    T_FEED_OK="%s -> %s"
    T_FALLBACK_OW="Подставляю репозитории OpenWrt %s / %s"
    T_FEEDS_SUMMARY="Рабочих репозиториев: %s, отключено: %s"
    T_FEEDS_NONE="Ни один репозиторий не доступен (лог: %s)"
    T_TIME_SYNC="Синхронизация времени и часового пояса"
    T_TIME_OK="Время синхронизировано: %s"
    T_LOCK_WAIT="opkg выполняется (PID: %s), ожидание до 90 сек..."
    T_LOCK_BUSY="opkg не завершился. Проверьте: ps w | grep opkg"
    T_LOCK_REMOVED="Удалена зависшая блокировка: %s"
    T_SEARCH_OW="Поиск зеркала для OpenWrt %s / %s"
    T_MIRROR_OW="Зеркало: %s"
    T_INDEX_FAIL="Не удалось скачать ни один индекс"
    T_INDEX_READY="Индекс собран: %s пакетов"
    T_NOT_IN_INDEX="Не найден в индексе: %s"
    T_ALREADY_INST="Всё запрошенное уже установлено"
    T_DOWNLOADING="Загрузка: %s"
    T_DOWNLOAD_FAIL="Сбой загрузки: %s"
    T_NO_FILES="Файлы пакетов не скачались"
    T_INST_OK="Установка завершена"
    T_RETRY_FORCE="Повтор с --force-depends --force-overwrite"
    T_SAVING_OPKG="Сохранение оригинального opkg"
    T_OPKG_SAVED="Сохранён как %s"
    T_OPKG_BROKEN="Бинарник %s нерабочий"
    T_CMD_READY="Команда iron доступна"
    T_WRAP_READY="Обёртка opkg установлена"
    T_DONE="Готово. Обычные команды: opkg update / opkg install <ПАКЕТ>"
    T_DIRECT_HINT="Если пакет не встал: iron get <ПАКЕТ>"
    T_ALREADY_INSTALLED="IronUpdate уже установлен (v%s)."
    T_UPDATED_BINARY="Обновлен исполняемый файл: %s"
    T_REVERTED="Система возвращена в исходное состояние"
    T_FEEDS_RESTORED="Исходные репозитории восстановлены"
    T_NO_BACKUP="Резервная копия %s не найдена"
    T_LANG_SAVED="Язык сохранён: Русский"
    T_LANG_PROMPT="Выберите язык / Select language / Sprache / Idioma:"
    T_USAGE_TITLE="Команды:"
    T_UPD_CHECK="Проверка наличия обновлений IronUpdate..."
    T_UPD_ERR="Не удалось получить данные обновления из репозитория"
    T_UPD_LATEST="У вас установлена последняя версия (%s). Обновление не требуется."
    T_UPD_AVAIL="Доступна новая версия: %s -> %s"
    T_UPD_CONFIRM="Вы хотите обновить IronUpdate сейчас? (y/n) [y]: "
    T_UPD_CANCEL="Обновление отменено"
    T_UPD_APPLY="Обновляю до версии %s..."
    T_UPD_DONE="IronUpdate успешно обновлён до версии %s"
}

lang_de() {
    CUR_LANG="de"
    T_BANNER_DESC="CyberFantomo Security Technologies :: IronUpdate"
    T_OK="OK"
    T_ERR="FEHLER"
    T_INFO="..."
    T_PICK_MIRRORS="Arbeitsfähige Spiegelserver auswählen"
    T_FEED_DEAD="Feed %s nicht erreichbar, deaktiviert"
    T_FEED_OK="%s -> %s"
    T_FALLBACK_OW="Setze OpenWrt %s / %s Fallback-Feeds"
    T_FEEDS_SUMMARY="Aktive Feeds: %s, deaktiviert: %s"
    T_FEEDS_NONE="Kein Feed erreichbar (Details in %s)"
    T_TIME_SYNC="Synchronisiere Zeit und Zeitzone"
    T_TIME_OK="Zeit synchronisiert: %s"
    T_LOCK_WAIT="opkg läuft bereits (PID: %s), warte bis zu 90s..."
    T_LOCK_BUSY="opkg wurde nicht beendet. Prüfe: ps w | grep opkg"
    T_LOCK_REMOVED="Veraltete Sperrdatei entfernt: %s"
    T_SEARCH_OW="Suche Spiegelserver für OpenWrt %s / %s"
    T_MIRROR_OW="Spiegelserver: %s"
    T_INDEX_FAIL="Paketindizes konnten nicht geladen werden"
    T_INDEX_READY="Index erstellt: %s Pakete"
    T_NOT_IN_INDEX="Nicht im Index gefunden: %s"
    T_ALREADY_INST="Alles Angefragte ist bereits installiert"
    T_DOWNLOADING="Herunterladen: %s"
    T_DOWNLOAD_FAIL="Download fehlgeschlagen: %s"
    T_NO_FILES="Keine Dateien heruntergeladen"
    T_INST_OK="Installation abgeschlossen"
    T_RETRY_FORCE="Wiederhole mit --force-depends --force-overwrite"
    T_SAVING_OPKG="Sichere originales opkg"
    T_OPKG_SAVED="Gespeichert als %s"
    T_OPKG_BROKEN="Binärdatei %s ist defekt"
    T_CMD_READY="Befehl 'iron' ist verfügbar"
    T_WRAP_READY="opkg Wrapper installiert"
    T_DONE="Bereit. Standardbefehle: opkg update / opkg install <PAKET>"
    T_DIRECT_HINT="Falls Fehler auftreten: iron get <PAKET>"
    T_ALREADY_INSTALLED="IronUpdate ist bereits installiert (v%s)."
    T_UPDATED_BINARY="Ausführbare Datei aktualisiert: %s"
    T_REVERTED="System in den Originalzustand zurückversetzt"
    T_FEEDS_RESTORED="Ursprüngliche distfeeds.conf wiederhergestellt"
    T_NO_BACKUP="Backup %s nicht gefunden"
    T_LANG_SAVED="Sprache gespeichert: Deutsch"
    T_LANG_PROMPT="Sprache wählen / Select language / Выберите язык / Idioma:"
    T_USAGE_TITLE="Befehle:"
    T_UPD_CHECK="Suche nach IronUpdate-Aktualisierungen..."
    T_UPD_ERR="Aktualisierungsdaten konnten nicht geladen werden"
    T_UPD_LATEST="Sie verwenden die neueste Version (%s). Kein Update erforderlich."
    T_UPD_AVAIL="Neue Version verfügbar: %s -> %s"
    T_UPD_CONFIRM="Möchten Sie IronUpdate jetzt aktualisieren? (y/n) [y]: "
    T_UPD_CANCEL="Aktualisierung abgebrochen"
    T_UPD_APPLY="Aktualisiere auf Version %s..."
    T_UPD_DONE="IronUpdate erfolgreich auf Version %s aktualisiert"
}

lang_es() {
    CUR_LANG="es"
    T_BANNER_DESC="CyberFantomo Security Technologies :: IronUpdate"
    T_OK="OK"
    T_ERR="ERROR"
    T_INFO="..."
    T_PICK_MIRRORS="Seleccionando espejos funcionales"
    T_FEED_DEAD="Repositorio %s no disponible, desactivado"
    T_FEED_OK="%s -> %s"
    T_FALLBACK_OW="Aplicando repositorios OpenWrt %s / %s de respaldo"
    T_FEEDS_SUMMARY="Repositorios activos: %s, desactivados: %s"
    T_FEEDS_NONE="Ningún repositorio disponible (detalles en %s)"
    T_TIME_SYNC="Sincronizando hora y zona horaria"
    T_TIME_OK="Hora sincronizada: %s"
    T_LOCK_WAIT="opkg en ejecución (PID: %s), esperando hasta 90s..."
    T_LOCK_BUSY="opkg no terminó. Comprobar: ps w | grep opkg"
    T_LOCK_REMOVED="Bloqueo residual eliminado: %s"
    T_SEARCH_OW="Buscando espejo para OpenWrt %s / %s"
    T_MIRROR_OW="Espejo: %s"
    T_INDEX_FAIL="No se pudo descargar ningún índice de paquetes"
    T_INDEX_READY="Índice compilado: %s paquetes"
    T_NOT_IN_INDEX="No encontrado en el índice: %s"
    T_ALREADY_INST="Todo lo solicitado ya está instalado"
    T_DOWNLOADING="Descargando: %s"
    T_DOWNLOAD_FAIL="Fallo al descargar: %s"
    T_NO_FILES="No se descargó ningún paquete"
    T_INST_OK="Instalación completada"
    T_RETRY_FORCE="Reintentando con --force-depends --force-overwrite"
    T_SAVING_OPKG="Guardando binario opkg original"
    T_OPKG_SAVED="Guardado como %s"
    T_OPKG_BROKEN="Binario %s no funciona"
    T_CMD_READY="Comando 'iron' disponible"
    T_WRAP_READY="Envoltorio opkg instalado"
    T_DONE="Listo. Comandos estándar: opkg update / opkg install <PAQUETE>"
    T_DIRECT_HINT="Si falla la instalación: iron get <PAQUETE>"
    T_ALREADY_INSTALLED="IronUpdate ya está instalado (v%s)."
    T_UPDATED_BINARY="Archivo ejecutable actualizado: %s"
    T_REVERTED="Sistema restaurado al estado original"
    T_FEEDS_RESTORED="distfeeds.conf original restaurado"
    T_NO_BACKUP="Copia de seguridad %s no encontrada"
    T_LANG_SAVED="Idioma guardado: Español"
    T_LANG_PROMPT="Selecciona idioma / Select language / Выберите язык / Sprache:"
    T_USAGE_TITLE="Comandos:"
    T_UPD_CHECK="Buscando actualizaciones de IronUpdate..."
    T_UPD_ERR="No se pudieron obtener datos de actualización"
    T_UPD_LATEST="Está utilizando la última versión (%s). No requiere actualización."
    T_UPD_AVAIL="Nueva versión disponible: %s -> %s"
    T_UPD_CONFIRM="¿Desea actualizar IronUpdate ahora? (y/n) [y]: "
    T_UPD_CANCEL="Actualización cancelada"
    T_UPD_APPLY="Actualizando a la versión %s..."
    T_UPD_DONE="IronUpdate actualizado correctamente a la versión %s"
}

set_language() {
    case "$1" in
        ru|RU) lang_ru ;;
        de|DE) lang_de ;;
        es|ES) lang_es ;;
        *)     lang_en ;;
    esac
    echo "LANG=$CUR_LANG" > "$CONF" 2>/dev/null || true
}

CLI_LANG=""
FILTERED_ARGS=""
for ARG in "$@"; do
    case "$ARG" in
        --lang=*|-l=*) CLI_LANG="${ARG#*=}" ;;
        --lang|-l)     CLI_LANG="NEXT" ;;
        *)
            if [ "$CLI_LANG" = "NEXT" ]; then
                CLI_LANG="$ARG"
            else
                FILTERED_ARGS="${FILTERED_ARGS:+$FILTERED_ARGS }$ARG"
            fi
            ;;
    esac
done
eval "set -- ${FILTERED_ARGS:-}"

if [ -n "$CLI_LANG" ] && [ "$CLI_LANG" != "NEXT" ]; then
    set_language "$CLI_LANG"
elif [ -f "$CONF" ]; then
    SAVED_LANG=$(grep -m1 '^LANG=' "$CONF" 2>/dev/null | cut -d= -f2)
    set_language "${SAVED_LANG:-en}"
else
    lang_en
fi

print_ok()   { printf "${GREEN}[%s]${RESET} %s\n" "$T_OK" "$1"; }
print_err()  { printf "${RED_BG}[%s]${RESET} %s\n" "$T_ERR" "$1" >&2; }
print_info() { printf "${YELLOW}[%s]${RESET} %s\n" "$T_INFO" "$1"; }
die()        { print_err "$1"; exit 1; }

banner() {
    printf "${BLUE}==============================================================================${RESET}\n"
    printf "${GREEN} %s\n" "$T_BANNER_DESC"
    printf "${YELLOW} Version: %s [%s] | Web: www.cbf.st                     ${RESET}\n" "$VERSION" "$VERSION_DATE"
    printf "${BLUE}==============================================================================${RESET}\n"
}

trap 'rm -f "$TMPGZ"' EXIT INT TERM

# ---------- синхронизация времени и таймзоны --------------------------------
sync_time() {
    print_info "$T_TIME_SYNC"
    date -s "@$(date +%s)" >/dev/null 2>&1 || true

    TZ_NAME=""
    if command -v curl >/dev/null 2>&1; then
        TZ_NAME=$( { curl -s --connect-timeout 2 http://ip-api.com/line/?fields=timezone; \
                     curl -s --connect-timeout 2 https://ipapi.co/timezone; \
                     curl -s --connect-timeout 2 http://ip-api.com/raw; } 2>/dev/null | head -n1 | tr -d '\r\n' )
    else
        for URL in "http://ip-api.com/line/?fields=timezone" "http://ip-api.com/raw"; do
            TZ_NAME=$(uclient-fetch -4 -T 3 -q -O - "$URL" 2>/dev/null | head -n1 | tr -d '\r\n')
            [ -n "$TZ_NAME" ] && break
        done
    fi

    if [ -n "$TZ_NAME" ] && [ -x /sbin/uci ]; then
        uci set system.@system[0].zonename="$TZ_NAME" 2>/dev/null || true
        uci commit system 2>/dev/null || true
        /etc/init.d/system reload >/dev/null 2>&1 || true
    fi

    MSG=$(printf "$T_TIME_OK" "$(date)")
    print_ok "$MSG"
}

# ---------- снятие блокировок opkg ------------------------------------------
opkg_running() {
    ps w 2>/dev/null | grep -v grep | grep '[o]pkg' |
        awk -v me="$$" -v par="$PPID" '$1 != me && $1 != par { print $1 }'
}

unlock_opkg() {
    HAVE_LOCK=0
    for L in $LOCKS; do
        [ -e "$L" ] && HAVE_LOCK=1
    done
    [ "$HAVE_LOCK" = 1 ] || return 0

    PIDS=$(opkg_running)
    if [ -n "$PIDS" ]; then
        MSG=$(printf "$T_LOCK_WAIT" "$(echo "$PIDS" | tr '\n' ' ')")
        print_info "$MSG"
        I=0
        while [ "$I" -lt 18 ]; do
            sleep 5
            I=$((I + 1))
            PIDS=$(opkg_running)
            [ -z "$PIDS" ] && break
        done
    fi

    if [ -n "$PIDS" ]; then
        print_err "$T_LOCK_BUSY"
        return 1
    fi

    for L in $LOCKS; do
        if [ -e "$L" ]; then
            rm -f "$L"
            MSG=$(printf "$T_LOCK_REMOVED" "$L")
            print_ok "$MSG"
        fi
    done
    return 0
}

# ---------- загрузка ---------------------------------------------------------
FETCH=""
for C in /bin/uclient-fetch /usr/bin/uclient-fetch /usr/bin/wget-real /usr/bin/wget; do
    [ -e "$C" ] && { FETCH="$C"; break; }
done
[ -n "$FETCH" ] || die "No uclient-fetch / wget found in system"

get() {
    URL="$1"; OUT="$2"
    echo "GET $URL" >>"$LOG"
    for FLAG in "-4" ""; do
        rm -f "$OUT"
        "$FETCH" $FLAG -T 7 --no-check-certificate -q -O "$OUT" "$URL" >>"$LOG" 2>&1
        if [ -s "$OUT" ]; then
            echo "  ok ($(wc -c <"$OUT") bytes)" >>"$LOG"
            return 0
        fi
    done
    echo "  fail" >>"$LOG"
    return 1
}

valid_gz() {
    if command -v gunzip >/dev/null 2>&1; then
        gunzip -c "$1" 2>/dev/null | head -c 32 | grep -q .
    else
        [ "$(wc -c <"$1")" -gt 400 ]
    fi
}

get_index() {
    get "$1" "$TMPGZ" && valid_gz "$TMPGZ"
}

# ---------- версия и архитектура --------------------------------------------
target() {
    VER=""
    ARCH=""
    if [ -f /etc/openwrt_release ]; then
        VER=$(. /etc/openwrt_release; echo "${DISTRIB_RELEASE:-}")
        ARCH=$(. /etc/openwrt_release; echo "${DISTRIB_ARCH:-}")
    fi
    if [ -z "$VER" ] && [ -f "$ORIG" ]; then
        VER=$(grep -o '[0-9][0-9]\.[0-9][0-9]\.[0-9]*' "$ORIG" | head -1)
    fi
    [ -n "$VER" ] && [ -n "$ARCH" ]
}

# ---------- подбор зеркала для одной строки фида ----------------------------
pick_mirror() {
    URL="$1"
    URLPATH=$(echo "$URL" | sed 's#^[a-z][a-z]*://[^/]*##')
    LIST="$URL"

    case "$URL" in
        *gl-inet*)
            for H in $GL_HOSTS; do
                LIST="$LIST ${H}${URLPATH}"
            done
            ;;
        https://*) LIST="$LIST $(echo "$URL" | sed 's#^https://#http://#')" ;;
        http://*)  LIST="$LIST $(echo "$URL" | sed 's#^http://#https://#')" ;;
    esac

    for CAND in $LIST; do
        if get_index "$CAND/Packages.gz"; then
            echo "$CAND"
            return 0
        fi
    done
    return 1
}

# ---------- починка distfeeds.conf ------------------------------------------
fix_feeds() {
    unlock_opkg || return 1
    [ -f "$FEEDS" ] || die "Feed file $FEEDS not found"
    [ -f "$ORIG" ] || cp "$FEEDS" "$ORIG"

    NEW="/tmp/.iron-feeds.$$"
    : >"$NEW"
    OKC=0
    DEADC=0
    FALLBACK=0

    print_info "$T_PICK_MIRRORS"

    while IFS= read -r LINE; do
        case "$LINE" in
            src/gz*) ;;
            *) printf '%s\n' "$LINE" >>"$NEW"; continue ;;
        esac

        FNAME=$(echo "$LINE" | awk '{print $2}')
        FURL=$(echo "$LINE" | awk '{print $3}')

        HIT=$(pick_mirror "$FURL")
        if [ -n "$HIT" ]; then
            echo "src/gz $FNAME $HIT" >>"$NEW"
            MSG=$(printf "$T_FEED_OK" "$FNAME" "$HIT")
            print_ok "$MSG"
            OKC=$((OKC + 1))
        else
            echo "# DEAD src/gz $FNAME $FURL" >>"$NEW"
            MSG=$(printf "$T_FEED_DEAD" "$FNAME")
            print_info "$MSG"
            DEADC=$((DEADC + 1))
            case "$FURL" in
                *kmod*) ;;
                *) FALLBACK=1 ;;
            esac
        fi
    done <"$ORIG"

    if [ "$FALLBACK" = 1 ] && target; then
        MSG=$(printf "$T_FALLBACK_OW" "$VER" "$ARCH")
        print_info "$MSG"
        for REPO in base luci packages routing; do
            for H in $OW_HOSTS; do
                U="$H/releases/$VER/packages/$ARCH/$REPO"
                if get_index "$U/Packages.gz"; then
                    echo "src/gz owrt_$REPO $U" >>"$NEW"
                    MSG=$(printf "$T_FEED_OK" "owrt_$REPO" "$U")
                    print_ok "$MSG"
                    OKC=$((OKC + 1))
                    break
                fi
            done
        done
    fi

    cp "$NEW" "$FEEDS"
    rm -f "$NEW"
    sed -i 's/^[[:space:]]*option[[:space:]]*check_signature/# option check_signature/' \
        /etc/opkg.conf 2>/dev/null

    if [ "$OKC" -gt 0 ]; then
        MSG=$(printf "$T_FEEDS_SUMMARY" "$OKC" "$DEADC")
        print_ok "$MSG"
        date +%s >"$CACHE"
        return 0
    fi

    MSG=$(printf "$T_FEEDS_NONE" "$LOG")
    print_err "$MSG"
    return 1
}

fix_cached() {
    if [ -f "$CACHE" ]; then
        AGE=$(( $(date +%s) - $(cat "$CACHE" 2>/dev/null || echo 0) ))
        [ "$AGE" -lt "$TTL" ] && return 0
    fi
    fix_feeds
}

# ---------- прямая установка .ipk ------------------------------------------
build_index() {
    rm -rf "$IPKDIR"
    mkdir -p "$IPKDIR/ipk"
    IDX="$IPKDIR/index"
    : >"$IDX"

    if target; then
        MSG=$(printf "$T_SEARCH_OW" "$VER" "$ARCH")
        print_info "$MSG"
        HOST=""
        for H in $OW_HOSTS; do
            if get_index "$H/releases/$VER/packages/$ARCH/base/Packages.gz"; then
                HOST="$H"
                break
            fi
        done
        if [ -n "$HOST" ]; then
            MSG=$(printf "$T_MIRROR_OW" "$HOST")
            print_ok "$MSG"
            for REPO in base packages luci routing; do
                U="$HOST/releases/$VER/packages/$ARCH/$REPO"
                get_index "$U/Packages.gz" || continue
                gunzip -c "$TMPGZ" 2>/dev/null |
                    sed "s#^Filename: #Filename: $U/#" >>"$IDX"
            done
        fi
    fi

    if [ -f "$ORIG" ]; then
        for FURL in $(awk '/^src\/gz/ && /gl-inet/ {print $3}' "$ORIG"); do
            HIT=$(pick_mirror "$FURL")
            [ -n "$HIT" ] || continue
            get_index "$HIT/Packages.gz" || continue
            gunzip -c "$TMPGZ" 2>/dev/null |
                sed "s#^Filename: #Filename: $HIT/#" >>"$IDX"
            print_ok "GL.iNet: $HIT"
        done
    fi

    if [ ! -s "$IDX" ]; then
        print_err "$T_INDEX_FAIL"
        return 1
    fi
    MSG=$(printf "$T_INDEX_READY" "$(grep -c '^Package: ' "$IDX")")
    print_ok "$MSG"
    return 0
}

lookup() {
    awk -v want="$1" 'BEGIN { RS = ""; FS = "\n" } {
        n = ""; f = ""; d = "";
        for (i = 1; i <= NF; i++) {
            if ($i ~ /^Package: /)  n = substr($i, 10);
            if ($i ~ /^Filename: /) f = substr($i, 11);
            if ($i ~ /^Depends: /)  d = substr($i, 10);
        }
        if (n == want) { print f "\t" d; exit }
    }' "$IDX"
}

direct_install() {
    unlock_opkg || return 1
    build_index || return 1

    INST=$("$REAL" list-installed 2>/dev/null | awk '{print $1}')
    QUEUE="$*"
    SEEN=""
    FILES=""

    while [ -n "$QUEUE" ]; do
        # shellcheck disable=SC2086
        set -- $QUEUE
        PKG="$1"
        shift
        QUEUE="$*"

        case " $SEEN " in *" $PKG "*) continue ;; esac
        SEEN="$SEEN $PKG"
        case "$PKG" in libc|libgcc|libgcc1|kernel|"") continue ;; esac
        echo "$INST" | grep -qx "$PKG" && continue

        FOUND=$(lookup "$PKG")
        if [ -z "$FOUND" ]; then
            MSG=$(printf "$T_NOT_IN_INDEX" "$PKG")
            print_info "$MSG"
            continue
        fi

        FILES="$FILES $(echo "$FOUND" | cut -f1)"
        printf "     + %s\n" "$PKG"

        for DEP in $(echo "$FOUND" | cut -f2 | sed 's/([^)]*)//g' | tr ',' ' '); do
            QUEUE="$QUEUE $DEP"
        done
    done

    if [ -z "$FILES" ]; then
        print_ok "$T_ALREADY_INST"
        return 0
    fi

    for U in $FILES; do
        FN=$(basename "$U")
        if get "$U" "$IPKDIR/ipk/$FN"; then
            MSG=$(printf "$T_DOWNLOADING" "$FN")
            print_ok "$MSG"
        else
            MSG=$(printf "$T_DOWNLOAD_FAIL" "$FN")
            print_err "$MSG"
            rm -f "$IPKDIR/ipk/$FN"
        fi
    done

    ls "$IPKDIR"/ipk/*.ipk >/dev/null 2>&1 || { print_err "$T_NO_FILES"; return 1; }

    if IRON_WRAP=1 "$REAL" install "$IPKDIR"/ipk/*.ipk; then
        print_ok "$T_INST_OK"
        return 0
    fi

    print_info "$T_RETRY_FORCE"
    IRON_WRAP=1 "$REAL" install --force-depends --force-overwrite "$IPKDIR"/ipk/*.ipk
}

# ---------- обновление утилиты (self-update) -------------------------------
self_update() {
    print_info "$T_UPD_CHECK"
    TMP_SCRIPT="/tmp/ironupdate_new.$$"

    if ! get "$UPDATE_URL" "$TMP_SCRIPT"; then
        print_err "$T_UPD_ERR"
        rm -f "$TMP_SCRIPT"
        return 1
    fi

    sed -i 's/\r$//' "$TMP_SCRIPT" 2>/dev/null || true
    NEW_VER=$(grep -m1 '^VERSION=' "$TMP_SCRIPT" | cut -d '"' -f2 | tr -d '\r')

    if [ -z "$NEW_VER" ]; then
        print_err "$T_UPD_ERR"
        rm -f "$TMP_SCRIPT"
        return 1
    fi

    if [ "$NEW_VER" = "$VERSION" ]; then
        MSG=$(printf "$T_UPD_LATEST" "$VERSION")
        print_ok "$MSG"
        rm -f "$TMP_SCRIPT"
        return 0
    fi

    MSG=$(printf "$T_UPD_AVAIL" "$VERSION" "$NEW_VER")
    printf "${BLUE}%s${RESET}\n" "$MSG"
    printf "%s" "$T_UPD_CONFIRM"
    read -r CONFIRM
    case "${CONFIRM:-y}" in
        y|Y|yes|YES|д|Д|да|ДА|"") ;;
        *)
            print_info "$T_UPD_CANCEL"
            rm -f "$TMP_SCRIPT"
            return 0
            ;;
    esac

    MSG=$(printf "$T_UPD_APPLY" "$NEW_VER")
    print_info "$MSG"
    cp -f "$TMP_SCRIPT" "$SELF"
    chmod 755 "$SELF"
    ln -sf "$SELF" "$LINK"
    rm -f "$TMP_SCRIPT"
    MSG=$(printf "$T_UPD_DONE" "$NEW_VER")
    print_ok "$MSG"
}

# ---------- установка в систему --------------------------------------------
do_install() {
    [ "$(id -u)" -eq 0 ] || die "Run as root: sh $0"

    REAL_CALL="$(readlink -f "$0" 2>/dev/null || echo "$0")"
    REAL_DEST="$(readlink -f "$SELF" 2>/dev/null || echo "$SELF")"

    if [ -x "$SELF" ] && [ -x "$REAL" ]; then
        CURRENT_INST_VER=$(grep -m1 '^VERSION=' "$SELF" 2>/dev/null | cut -d '"' -f2 | tr -d '\r')
        MSG=$(printf "$T_ALREADY_INSTALLED" "${CURRENT_INST_VER:-$VERSION}")
        print_ok "$MSG"

        if [ "$REAL_CALL" != "$REAL_DEST" ] && [ -f "$0" ]; then
            cp -f "$0" "$SELF"
            chmod 755 "$SELF"
            ln -sf "$SELF" "$LINK"
            MSG=$(printf "$T_UPDATED_BINARY" "$SELF")
            print_info "$MSG"
        fi

        [ -n "$CLI_LANG" ] && set_language "$CLI_LANG"
        return 0
    fi

    if [ -z "$CLI_LANG" ] && [ ! -f "$CONF" ]; then
        echo "$T_LANG_PROMPT"
        echo "  1) English   2) Русский   3) Deutsch   4) Español"
        read -r -p "Choice [1]: " LANG_CHOICE
        case "$LANG_CHOICE" in
            2) set_language "ru" ;;
            3) set_language "de" ;;
            4) set_language "es" ;;
            *) set_language "en" ;;
        esac
    fi

    sync_time

    print_info "$T_SAVING_OPKG"
    if [ ! -x "$REAL" ] || head -c 2 "$REAL" 2>/dev/null | grep -q '#!'; then
        if [ -x /bin/opkg ] && ! head -c 2 /bin/opkg | grep -q '#!'; then
            cp /bin/opkg "$REAL"
        elif [ -x /rom/bin/opkg ]; then
            cp /rom/bin/opkg "$REAL"
        else
            die "Original opkg binary not found"
        fi
        chmod 755 "$REAL"
    fi
    "$REAL" --version >/dev/null 2>&1 || { MSG=$(printf "$T_OPKG_BROKEN" "$REAL"); die "$MSG"; }
    MSG=$(printf "$T_OPKG_SAVED" "$REAL")
    print_ok "$MSG"

    cp "$0" "$SELF"
    chmod 755 "$SELF"
    ln -sf "$SELF" "$LINK"
    print_ok "$T_CMD_READY"

    cat >/bin/opkg <<'EOF'
#!/bin/sh
REAL=/bin/opkg-real
IRON=/usr/sbin/ironupdate

[ -x "$REAL" ] || { echo "opkg: $REAL missing" >&2; exit 127; }
[ -n "${IRON_WRAP:-}" ] && exec "$REAL" "$@"
IRON_WRAP=1
export IRON_WRAP
[ -x "$IRON" ] || exec "$REAL" "$@"

CMD=""
for A in "$@"; do
    case "$A" in -*) ;; *) CMD="$A"; break ;; esac
done

case "$CMD" in
update)
    "$IRON" fix
    exec "$REAL" update
    ;;
install)
    "$IRON" fix >/dev/null 2>&1
    if "$REAL" "$@"; then exit 0; fi
    PKGS=""
    SKIP=1
    for A in "$@"; do
        if [ "$SKIP" = 1 ] && [ "$A" = "install" ]; then SKIP=0; continue; fi
        case "$A" in -*) ;; *) PKGS="$PKGS $A" ;; esac
    done
    [ -n "$PKGS" ] || exit 1
    echo "opkg: trying direct .ipk fallback..."
    exec "$IRON" get $PKGS
    ;;
*)
    exec "$REAL" "$@"
    ;;
esac
EOF
    chmod 755 /bin/opkg
    print_ok "$T_WRAP_READY"

    echo
    printf "${GREEN}%s${RESET}\n" "$T_DONE"
    printf "${YELLOW}%s${RESET}\n" "$T_DIRECT_HINT"
}

do_uninstall() {
    [ -e /usr/bin/wget-real ] && mv -f /usr/bin/wget-real /usr/bin/wget
    [ -x "$REAL" ] && mv -f "$REAL" /bin/opkg
    [ -f "$ORIG" ] && cp "$ORIG" "$FEEDS"
    rm -f "$SELF" "$LINK" "$CACHE" "$CONF"
    print_ok "$T_REVERTED"
}

cmd_help() {
    banner
    printf "${YELLOW}%s${RESET}\n" "$T_USAGE_TITLE"
    echo "  sh ironupdate.sh                  install"
    echo "  sh ironupdate.sh --lang=ru        install with Russian language"
    echo "  iron get <PKG>                    download & install .ipk directly"
    echo "  iron add <PKG>                    install via feeds with .ipk fallback"
    echo "  iron fix                          test mirrors & patch distfeeds.conf"
    echo "  iron unlock                       remove stuck opkg lock files"
    echo "  iron time                         synchronize time & timezone"
    echo "  iron self-update                  check for updates and update tool"
    echo "  iron lang [en|ru|de|es]           change language"
    echo "  iron feeds                        list active and dead feeds"
    echo "  iron restore                      restore original distfeeds.conf"
    echo "  iron uninstall                    revert everything"
    echo
    printf "Log: %s\n" "$LOG"
}

# ---------- определение команды по умолчанию -------------------------------
REAL_CALL="$(readlink -f "$0" 2>/dev/null || echo "$0")"
REAL_DEST="$(readlink -f "$SELF" 2>/dev/null || echo "$SELF")"

if [ "$REAL_CALL" = "$REAL_DEST" ]; then
    DEFAULT_ACTION="help"
else
    DEFAULT_ACTION="install"
fi

ACTION="${1:-$DEFAULT_ACTION}"

# ---------- разбор команды --------------------------------------------------
case "$ACTION" in
install)
    banner
    do_install
    ;;
time)
    sync_time
    ;;
unlock)
    unlock_opkg
    ;;
fix)
    fix_feeds
    ;;
update)
    banner
    sync_time
    fix_feeds
    IRON_WRAP=1 "$REAL" update
    ;;
get)
    shift
    [ $# -gt 0 ] || die "Specify package: iron get <pkg>"
    banner
    direct_install "$@"
    ;;
add)
    shift
    [ $# -gt 0 ] || die "Specify package: iron add <pkg>"
    banner
    fix_cached
    IRON_WRAP=1 "$REAL" install "$@" && exit 0
    direct_install "$@"
    ;;
feeds)
    printf "${YELLOW}Active:${RESET}\n"
    grep '^src/gz' "$FEEDS" 2>/dev/null || echo "  none"
    printf "${YELLOW}Disabled:${RESET}\n"
    grep '^# DEAD' "$FEEDS" 2>/dev/null || echo "  none"
    ;;
lang)
    shift
    if [ $# -gt 0 ]; then
        set_language "$1"
        print_ok "$T_LANG_SAVED"
    else
        echo "$T_LANG_PROMPT"
        echo "  1) English   2) Русский   3) Deutsch   4) Español"
        read -r -p "Choice [1]: " CH
        case "$CH" in
            2) set_language "ru" ;;
            3) set_language "de" ;;
            4) set_language "es" ;;
            *) set_language "en" ;;
        esac
        print_ok "$T_LANG_SAVED"
    fi
    ;;
self-update|upgrade)
    banner
    self_update
    ;;
restore)
    [ -f "$ORIG" ] || { MSG=$(printf "$T_NO_BACKUP" "$ORIG"); die "$MSG"; }
    cp "$ORIG" "$FEEDS"
    rm -f "$CACHE"
    print_ok "$T_FEEDS_RESTORED"
    ;;
uninstall)
    banner
    do_uninstall
    ;;
help|-h|--help)
    cmd_help
    ;;
*)
    cmd_help
    ;;
esac