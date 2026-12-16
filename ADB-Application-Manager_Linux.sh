#!/usr/bin/env bash
# ADB Application Manager v2.0 (Linux Edition) by TheZenitiK
set -u

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR" || exit 2

APP_VERSION="2.0"
AUTHOR="TheZenitiK"

# --- ANSI Colors ---
if [[ -t 1 ]]; then
  GREEN=$'\033[92m'
  RED=$'\033[91m'
  CYAN=$'\033[96m'
  DARKCYAN=$'\033[36m'
  BLUE=$'\033[94m'
  YELLOW=$'\033[93m'
  GRAY=$'\033[90m'
  WHITE=$'\033[97m'
  BOLD=$'\033[1m'
  BADGE_ERR=$'\033[41;97m'
  BADGE_OK=$'\033[42;30m'
  BADGE_WARN=$'\033[43;30m'
  BADGE_INFO=$'\033[46;30m'
  BADGE_VER=$'\033[44;97m'
  RESET=$'\033[0m'
else
  GREEN="" RED="" CYAN="" DARKCYAN="" BLUE="" YELLOW="" GRAY="" WHITE="" BOLD=""
  BADGE_ERR="" BADGE_OK="" BADGE_WARN="" BADGE_INFO="" BADGE_VER="" RESET=""
fi

print_header() {
  printf '%b\n' "  ${CYAN}    ___    ____   ____     __  ___${RESET}"
  printf '%b\n' "  ${CYAN}   /   |  / __ \\ / __ )   /  |/  /___ _____  ____ _____ ____  _____${RESET}"
  printf '%b\n' "  ${CYAN}  / /| | / / / // __  |  / /|_/ / __ \`/ __ \\/ __ \`/ __ \`/ _ \\/ ___/${RESET}"
  printf '%b\n' "  ${DARKCYAN} / ___ |/ /_/ // /_/ /  / /  / / /_/ / / / / /_/ / /_/ /  __/ /${RESET}"
  printf '%b\n' "  ${DARKCYAN}/_/  |_/_____//_____/  /_/  /_/\\__,_/_/ /_/\\__,_/\\__, /\\___/_/${RESET}"
  printf '%b\n' "    ${WHITE}${BOLD}ADB Application Manager${RESET}  ${WHITE}v${APP_VERSION}  ${AUTHOR}${RESET}      ${DARKCYAN}/____/${RESET}"
  printf '%b\n' "  ${DARKCYAN}======================================================================${RESET}"
}

# --- Locate adb binary (local ./adb first, then system PATH) ---
ADB_BIN=""
if [[ -f "$SCRIPT_DIR/adb" ]]; then
  if [[ ! -x "$SCRIPT_DIR/adb" ]]; then
    chmod +x "$SCRIPT_DIR/adb" 2>/dev/null || true
  fi
  if [[ -x "$SCRIPT_DIR/adb" ]]; then
    ADB_BIN="$SCRIPT_DIR/adb"
  fi
elif command -v adb >/dev/null 2>&1; then
  ADB_BIN="$(command -v adb)"
fi

if [[ -z "$ADB_BIN" ]]; then
  clear
  print_header
  echo
  printf '%b\n' "  ${BADGE_ERR}  ERROR / ОШИБКА  ${RESET} ${RED}adb binary not found / Не найден файл adb${RESET}"
  echo
  echo "  EN: Place the 'adb' binary from Linux Android SDK Platform-Tools"
  echo "      next to this script (and run: chmod +x adb), or install adb via apt/pacman."
  echo
  echo "  RU: Поместите файл 'adb' из Linux Android SDK Platform-Tools в папку"
  echo "      со скриптом (chmod +x adb) или установите adb в систему."
  echo
  read -r -n1 -s -p "  Press any key / Нажмите любую клавишу..."
  echo
  exit 2
fi

# --- Package Lists (v2.0) ---
PACKAGES_MIUI_HYPEROS=(
  "com.miui.player"
  "com.miui.browser"
  "com.miui.videoplayer"
  "com.facebook.appmanager"
  "com.netflix.mediaclient"
  "com.amazon.mShop.android.client"
  "com.mipay.in"
  "com.xiaomi.mipicks"
  "com.xiaomi.gamebox"
  "com.xiaomi.wallpaper.carousel"
  "com.xiaomi.shareme"
  "com.miui.notes"
  "com.miui.weather"
  "com.miui.music"
  "com.miui.fmradio"
  "com.miui.coins"
  "com.miui.daemon"
  "com.miui.compass"
  "com.miui.remote"
  "com.miui.analytics"
  "com.miui.msa.global"
  "com.miui.hybrid"
  "com.miui.hybrid.accessory"
  "com.miui.yellowpage"
  "com.miui.bugreport"
  "com.miui.miservice"
  "com.xiaomi.glgm"
  "com.mi.globalminusscreen"
  "com.mi.health"
  "com.xiaomi.payment"
)

PACKAGES_ORIGINOS=(
  "com.bbk.appstore"
  "com.vivo.compass"
  "com.vivo.browser"
  "com.vivo.globalsearch"
  "com.vivo.weather"
  "com.vivo.blum.ai"
  "com.vivo.wallet"
  "com.vivo.calculator"
  "com.vivo.filemanager"
  "com.vivo.music"
  "com.vivo.gallery"
  "com.vivo.game"
  "com.vivo.email"
  "com.vivo.health"
  "com.vivo.hiboard"
  "com.vivo.magazine"
  "com.vivo.tips"
  "com.vivo.easyshare"
  "com.vivo.video"
)

PACKAGES_COLOROS=(
  "com.oppo.market"
  "com.coloros.weather.service"
  "com.oneplus.calculator"
  "com.coloros.browser"
  "com.oppo.browser"
  "com.heytap.browser"
  "com.oppo.music"
  "com.heytap.music"
  "com.coloros.filemanager"
  "com.heytap.pictorial"
  "com.heytap.cloud"
  "com.coloros.gamespace"
  "com.oplus.games"
  "com.nearme.gamecenter"
  "com.coloros.compass2"
  "com.coloros.kidsmode"
  "com.coloros.video"
  "com.oppo.quicksearchbox"
  "com.finshell.fin"
)

PACKAGES_REALMEUI=(
  "com.heytap.market"
  "com.realmepay.in"
  "com.realme.calendar"
  "com.oplus.music"
  "com.heytap.music"
  "com.coloros.assistantscreen"
  "com.heytap.browser"
  "com.facebook.system"
  "com.facebook.services"
  "com.heytap.themestore"
  "com.heytap.pictorial"
  "com.heytap.cloud"
  "com.oplus.games"
  "com.nearme.gamecenter"
  "com.realme.link"
  "com.realme.wellbeing"
  "com.realme.movieshot"
  "com.coloros.compass2"
  "com.oppo.quicksearchbox"
  "com.finshell.fin"
)

PACKAGES_GOOGLE_APPS=(
  "com.google.android.apps.tachyon"
  "com.google.android.apps.one"
  "com.google.android.apps.maps"
  "com.google.android.music"
  "com.google.android.videos"
  "com.android.chrome"
  "com.google.android.gm"
  "com.google.android.youtube"
  "com.google.android.gms.location.devicehealth"
  "com.google.android.projection.gearhead"
  "com.google.android.apps.wellbeing"
  "com.google.android.googlequicksearchbox"
  "com.google.android.calendar"
  "com.google.android.apps.photos"
  "com.google.android.apps.lens"
  "com.google.android.apps.safetyhub"
  "com.google.android.marvin.talkback"
  "com.google.android.apps.restore"
  "com.google.android.apps.nbu.files"
  "com.google.android.apps.magazines"
)

PACKAGES_PREINSTALLED_APPS=(
  "ru.oneme.app"
  "com.yandex.browser"
  "com.yandex.searchapp"
  "ru.yandex.yandexmaps"
  "com.yandex.disk"
  "ru.yandex.mail"
  "com.yandex.music"
  "ru.yandex.weather"
  "ru.yandex.delivery"
  "com.yandex.studio"
  "ru.yandex.androidkeyboard"
  "com.vkontakte.android"
  "com.vk.vkvideo"
  "ru.odnoklassniki"
  "ru.mail"
  "ru.mail.marusia"
  "ru.rustore"
  "ru.dublgis.dgismobile"
  "ru.dublgis"
  "ru.mirpay"
  "ru.rostel"
  "com.zen.android"
  "ru.rutube.app"
  "ru.litres.android"
  "com.ncloudtech.cloudoffice"
  "ru.crpt.mark"
  "com.kaspersky.mobile"
  "com.facebook.katana"
  "com.instagram.android"
  "com.tencent.mm"
  "com.zhiliaoapp.musically"
  "com.zhiliaoapp.musically.lite"
  "com.alibaba.intl.android.apps.library"
  "com.sina.weibo"
  "com.xender"
  "com.tencent.mobileqq"
  "com.baidu.searchbox"
  "com.huawei.appgallery"
)

PACKAGES_SPYWARE=(
  "com.adups.fota"
  "com.adups.fota.sysoper"
  "com.fw.upgrade.sysoper"
  "com.redstone.ota.ui"
  "com.ironsource.appcloud.oobe"
  "com.ironsource.appcloud.oobe.hife"
  "com.aura.oobe.solutions"
  "com.digitalturbine.ignite"
  "com.dti.folderlauncher"
  "com.taboola.mip"
  "com.glance.internet"
  "com.cleanmaster.mguard"
  "com.cleanmaster.security"
  "com.cootek.smartinputv5"
  "com.emoji.keyboard.touchpal"
  "com.qihoo360.mobilesafe"
  "com.mediatek.mtklogger"
  "com.transsion.aha.games"
  "com.transsion.palmstore"
  "com.nearme.statistics.rom"
  "com.heytap.mcs"
  "com.huawei.bd"
  "com.huawei.hiview"
  "com.android.providers.partnerbookmarks"
  "com.mspy"
  "com.flexispy"
  "com.spyzie"
  "com.kidsguard"
  "com.cocospy"
  "com.ikeymonitor"
  "com.xnspy"
  "com.thetruthspy"
  "com.retina.x"
  "com.hoverwatch"
  "com.spyera"
  "com.spyeraagent"
  "com.mobistealth"
  "com.spybubble"
  "com.spyic"
)

LANG_CODE="EN"
DEVICE_SERIAL=""
DEVICE_BRAND="Unknown"
DEVICE_MODEL="Unknown"
DEVICE_NAME="Unknown"
DEVICE_ANDROID="Unknown"

apply_lang() {
  if [[ "$LANG_CODE" == "RU" ]]; then
    MSG_SCANNING="Поиск подключенных Android-устройств..."
    MSG_MULTI_TITLE="Найдено несколько устройств - выберите нужное"
    MSG_WELCOME="Добро пожаловать в ADB Application Manager v${APP_VERSION}!"
    MSG_DEV_BRAND="Производитель "
    MSG_DEV_MODEL="Модель        "
    MSG_DEV_CODE="Кодовое имя   "
    MSG_DEV_ANDR="Версия ОС     "
    MSG_DEV_SER="Серийный ID   "
    MSG_DEV_STAT="Статус ADB    "
    MSG_STATUS_OK="Подключено"
    MSG_PRESS_CONTINUE="Нажмите любую клавишу для перехода в главное меню..."
    MSG_UNAUTH_TITLE="Устройство найдено, но НЕ АВТОРИЗОВАНО"
    MSG_UNAUTH_TIP1="1. Разблокируйте экран телефона и нажмите 'Разрешить отладку по USB'."
    MSG_UNAUTH_TIP2="2. Поставьте галочку 'Всегда разрешать для этого компьютера'."
    MSG_OFFLINE_TITLE="Устройство в статусе OFFLINE"
    MSG_OFFLINE_TIP="Переподключите USB-кабель или выключите/включите отладку по USB."
    MSG_BADGE_NODEV="НЕТ СВЯЗИ"
    MSG_BADGE_ERR="ОШИБКА"
    MSG_BADGE_WARN="ВНИМАНИЕ"
    MSG_BADGE_INFO="ИНФО"
    MSG_NO_DEV_TITLE="Android-устройство не обнаружено"
    MSG_NO_DEV_TIP1="1. Включите 'Для разработчиков' и 'Отладка по USB' на телефоне."
    MSG_NO_DEV_TIP2="2. Используйте кабель с передачей данных (не только зарядка)."
    MSG_NO_DEV_TIP3="3. Проверьте права udev / USB-доступ в Linux."
    MSG_PRESS_SPACE_RETRY="Нажмите ПРОБЕЛ для повторного поиска..."
    MSG_ACTIVE_DEV="Активное устройство"
    MSG_MENU_HEADER="Выберите категорию оболочки или приложений:"
    MSG_ORIGIN_WARN="Если нет защиты"
    MSG_GRP_PREINST="Предустановленное ПО    (Яндекс, RuStore, ВК, Госуслуги)"
    MSG_GRP_SPYWARE="Вредоносное ПО и слежка (FOTA-бэкдоры, реклама, трекеры)"
    MSG_GRP_CUSTOM_PRESET="Свой список из Script Builder"
    MSG_MENU_SEARCH="Поиск и удаление пакетов на телефоне"
    MSG_MENU_CUSTOM="Удаление по имени пакета"
    MSG_MENU_RENEW="Восстановление удаленных приложений"
    MSG_EXIT="Выход"
    MSG_ENTER_NUM="Введите номер"
    MSG_INVALID="Неверный ввод. Попробуйте еще раз."
    MSG_SEARCH_TITLE="Поиск пакетов на устройстве"
    MSG_SEARCH_HINT="Введите ключевое слово (например: xiaomi, vivo, yandex, facebook):"
    MSG_SEARCH_PROMPT="Ключевое слово"
    MSG_SEARCHING="Поиск пакетов на устройстве..."
    MSG_SEARCH_NONE="Подходящие пакеты на устройстве не найдены."
    MSG_SEARCH_RESULTS="Найдено по запросу"
    MSG_TOTAL_FOUND="Всего"
    MSG_SEARCH_ACT_INTERACT="Взаимодействовать со списком (удалять по номеру)"
    MSG_SEARCH_INTERACT_TITLE="Выберите номер пакета для удаления"
    MSG_TAG_REMOVED="УДАЛЕН"
    MSG_CUSTOM_TITLE="Удаление по точному имени пакета (User 0)"
    MSG_CUSTOM_HINT="Введите полное имя пакета (например: com.example.app):"
    MSG_CUSTOM_WARN="Убедитесь в точности имени пакета перед удалением!"
    MSG_PKG_NAME="Имя пакета"
    MSG_SELECTED_PKG="Выбранный пакет"
    MSG_CONFIRM_YES="Введите Y для удаления или Enter для отмены"
    MSG_CANCELLED="Операция отменена."
    MSG_GROUP_LABEL="Категория"
    MSG_EMPTY_GROUP="В этой категории не выбрано ни одного пакета."
    MSG_SELECT_UNINSTALL="Выберите номер пакета для удаления (User 0)"
    MSG_UNINSTALL_ALL="Удалить ВСЕ в этой категории"
    MSG_BACK_MAIN="Назад в главное меню"
    MSG_CONFIRM_ALL_WARN="Вы уверены, что хотите удалить ВСЕ пакеты в этой категории?"
    MSG_CONFIRM_YN="Подтвердить [Y/N]"
    MSG_START_UNINSTALL="Запуск УДАЛЕНИЯ для User 0"
    MSG_NOT_INSTALLED="не установлен"
    MSG_SUMMARY="Итог"
    MSG_CNT_OK="Успешно"
    MSG_CNT_SKIP="Пропущено"
    MSG_CNT_ERR="Ошибок"
    MSG_RENEW_TITLE="Восстановление удаленных приложений (User 0)"
    MSG_RENEW_SUB="Выберите категорию или просмотрите все удаленные на телефоне"
    MSG_RENEW_ALL_DELETED="Посмотреть ВСЕ удаленные приложения и восстановить"
    MSG_RENEW_CUSTOM="Восстановить вручную по имени пакета"
    MSG_SCAN_DELETED="Поиск всех удаленных приложений для User 0..."
    MSG_DELETED_TITLE="Удаленные приложения, доступные для восстановления"
    MSG_NO_DELETED="Удаленных системных приложений для User 0 не найдено."
    MSG_MULTI_PICK_HINT="Подсказка: введите одну цифру (3) или несколько через пробел (1 3 5)"
    MSG_RENEW_GRP="Категория восстановления"
    MSG_SELECT_RENEW="Выберите номер пакета для восстановления (User 0)"
    MSG_RENEW_ALL="Восстановить ВСЕ"
    MSG_BACK_RENEW="Назад в меню восстановления"
    MSG_START_RENEW="Запуск ВОССТАНОВЛЕНИЯ для User 0"
    MSG_CONN_LOST="Связь с устройством потеряна"
    MSG_PRESS_KEY="Нажмите любую клавишу для продолжения..."
    MSG_GOODBYE="Выход из ADB Application Manager v${APP_VERSION}. До встречи!"
  else
    MSG_SCANNING="Scanning for connected Android devices..."
    MSG_MULTI_TITLE="Multiple devices detected - select target"
    MSG_WELCOME="Welcome to ADB Application Manager v${APP_VERSION}!"
    MSG_DEV_BRAND="Manufacturer  "
    MSG_DEV_MODEL="Device Model  "
    MSG_DEV_CODE="Codename      "
    MSG_DEV_ANDR="OS Version    "
    MSG_DEV_SER="Serial ID     "
    MSG_DEV_STAT="ADB Status    "
    MSG_STATUS_OK="Connected"
    MSG_PRESS_CONTINUE="Press any key to open the Main Menu..."
    MSG_UNAUTH_TITLE="Device found, waiting for authorization"
    MSG_UNAUTH_TIP1="1. Unlock your phone and tap 'Allow USB debugging'."
    MSG_UNAUTH_TIP2="2. Check 'Always allow from this computer'."
    MSG_OFFLINE_TITLE="Device status is OFFLINE"
    MSG_OFFLINE_TIP="Reconnect the USB cable or toggle USB Debugging off/on."
    MSG_BADGE_NODEV="NO DEVICE"
    MSG_BADGE_ERR="ERROR"
    MSG_BADGE_WARN="WARNING"
    MSG_BADGE_INFO="INFO"
    MSG_NO_DEV_TITLE="No Android device detected"
    MSG_NO_DEV_TIP1="1. Enable Developer Options and USB Debugging on your phone."
    MSG_NO_DEV_TIP2="2. Use a data-capable USB cable (not charge-only)."
    MSG_NO_DEV_TIP3="3. Check Linux udev / USB permissions for ADB."
    MSG_PRESS_SPACE_RETRY="Press SPACE to scan again..."
    MSG_ACTIVE_DEV="Active device"
    MSG_MENU_HEADER="Select device OS or category:"
    MSG_ORIGIN_WARN="If unprotected"
    MSG_GRP_PREINST="Pre-installed Apps      (Yandex, RuStore, Social, etc.)"
    MSG_GRP_SPYWARE="Spyware & Adware        (OEM backdoors, ad-installers)"
    MSG_GRP_CUSTOM_PRESET="Custom Builder Preset"
    MSG_MENU_SEARCH="Search & uninstall packages on phone"
    MSG_MENU_CUSTOM="Uninstall by exact package name"
    MSG_MENU_RENEW="App Renewal (Restore uninstalled apps)"
    MSG_EXIT="Exit"
    MSG_ENTER_NUM="Enter number"
    MSG_INVALID="Invalid input. Please try again."
    MSG_SEARCH_TITLE="Search Installed Packages on Device"
    MSG_SEARCH_HINT="Enter keyword (e.g. xiaomi, vivo, yandex, facebook):"
    MSG_SEARCH_PROMPT="Keyword"
    MSG_SEARCHING="Searching packages on device..."
    MSG_SEARCH_NONE="No matching packages found on device."
    MSG_SEARCH_RESULTS="Matches for"
    MSG_TOTAL_FOUND="Found"
    MSG_SEARCH_ACT_INTERACT="Interact with list (delete by number)"
    MSG_SEARCH_INTERACT_TITLE="Pick package number to uninstall"
    MSG_TAG_REMOVED="REMOVED"
    MSG_CUSTOM_TITLE="Custom Package Uninstall (User 0)"
    MSG_CUSTOM_HINT="Enter full package ID (e.g. com.example.app):"
    MSG_CUSTOM_WARN="Double-check the package name before removing!"
    MSG_PKG_NAME="Package name"
    MSG_SELECTED_PKG="Selected package"
    MSG_CONFIRM_YES="Type Y to confirm, or press Enter to cancel"
    MSG_CANCELLED="Operation cancelled."
    MSG_GROUP_LABEL="Category"
    MSG_EMPTY_GROUP="This category has no packages configured."
    MSG_SELECT_UNINSTALL="Select package number to uninstall (User 0)"
    MSG_UNINSTALL_ALL="Uninstall ALL in this category"
    MSG_BACK_MAIN="Back to Main Menu"
    MSG_CONFIRM_ALL_WARN="Uninstall ALL packages in this category?"
    MSG_CONFIRM_YN="Confirm [Y/N]"
    MSG_START_UNINSTALL="Starting UNINSTALL for User 0"
    MSG_NOT_INSTALLED="not installed"
    MSG_SUMMARY="Summary"
    MSG_CNT_OK="Succeeded"
    MSG_CNT_SKIP="Skipped"
    MSG_CNT_ERR="Errors"
    MSG_RENEW_TITLE="App Renewal - Restore for User 0"
    MSG_RENEW_SUB="Select a category or view all uninstalled packages"
    MSG_RENEW_ALL_DELETED="View ALL uninstalled packages & restore"
    MSG_RENEW_CUSTOM="Restore manually by package name"
    MSG_SCAN_DELETED="Scanning uninstalled packages for User 0..."
    MSG_DELETED_TITLE="Uninstalled system packages available to restore"
    MSG_NO_DELETED="No uninstalled packages found for User 0."
    MSG_MULTI_PICK_HINT="Tip: enter one number (e.g. 3) or several (e.g. 1 3 5)"
    MSG_RENEW_GRP="Renewal Category"
    MSG_SELECT_RENEW="Select package number to restore (User 0)"
    MSG_RENEW_ALL="Restore ALL"
    MSG_BACK_RENEW="Back to Renewal Menu"
    MSG_START_RENEW="Starting RENEWAL for User 0"
    MSG_CONN_LOST="Connection lost or device busy"
    MSG_PRESS_KEY="Press any key to continue..."
    MSG_GOODBYE="Exiting ADB Application Manager v${APP_VERSION}. Goodbye!"
  fi
}

pause_key() {
  echo
  printf '%b' "  ${CYAN}${1:-$MSG_PRESS_KEY}${RESET}"
  read -r -n1 -s
  echo
}

print_bad_input() {
  echo
  printf '%b\n' "  ${BADGE_ERR}  ${MSG_BADGE_ERR}  ${RESET} ${RED}${MSG_INVALID}${RESET}"
  sleep 1.5
}

verify_device_state() {
  local state
  state=$("$ADB_BIN" -s "$DEVICE_SERIAL" get-state 2>/dev/null | tr -d '\r')
  if [[ "$state" == "device" ]]; then
    return 0
  fi
  echo
  printf '%b\n' "  ${BADGE_ERR}  ${MSG_BADGE_ERR}  ${RESET} ${RED}${MSG_CONN_LOST} (${state:-offline})${RESET}"
  pause_key
  return 1
}

select_language() {
  while true; do
    clear
    print_header
    echo
    echo "  Select interface language / Выберите язык интерфейса:"
    echo
    printf '%b\n' "    ${CYAN}[1]${RESET}  English"
    printf '%b\n' "    ${CYAN}[2]${RESET}  Русский"
    echo
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "    ${GRAY}[0]  Exit / Выход${RESET}"
    echo
    read -r -p "  Choice / Выбор: " lang_choice
    case "$lang_choice" in
      0) exit 0 ;;
      1) LANG_CODE="EN"; apply_lang; return 0 ;;
      2) LANG_CODE="RU"; apply_lang; return 0 ;;
    esac
  done
}

check_device() {
  while true; do
    clear
    print_header
    echo
    printf '%b\n' "  ${YELLOW}${MSG_SCANNING}${RESET}"
    "$ADB_BIN" start-server >/dev/null 2>&1

    local ready_serials=() unauth_serials=() offline_serials=()
    while read -r serial state _; do
      [[ -z "${serial:-}" || "$serial" == "List" ]] && continue
      case "$state" in
        device) ready_serials+=("$serial") ;;
        unauthorized) unauth_serials+=("$serial") ;;
        offline) offline_serials+=("$serial") ;;
      esac
    done < <("$ADB_BIN" devices 2>/dev/null | tr -d '\r')

    if (( ${#ready_serials[@]} == 0 )); then
      clear
      print_header
      echo
      if (( ${#unauth_serials[@]} > 0 )); then
        printf '%b\n' "  ${BADGE_WARN}  UNAUTHORIZED  ${RESET} ${YELLOW}${MSG_UNAUTH_TITLE}${RESET}"
        echo
        echo "    $MSG_UNAUTH_TIP1"
        echo "    $MSG_UNAUTH_TIP2"
      elif (( ${#offline_serials[@]} > 0 )); then
        printf '%b\n' "  ${BADGE_ERR}  OFFLINE  ${RESET} ${RED}${MSG_OFFLINE_TITLE}${RESET}"
        echo
        echo "    $MSG_OFFLINE_TIP"
      else
        printf '%b\n' "  ${BADGE_ERR}  ${MSG_BADGE_NODEV}  ${RESET} ${RED}${MSG_NO_DEV_TITLE}${RESET}"
        echo
        echo "    $MSG_NO_DEV_TIP1"
        echo "    $MSG_NO_DEV_TIP2"
        echo "    $MSG_NO_DEV_TIP3"
      fi
      echo
      printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
      pause_key "$MSG_PRESS_SPACE_RETRY"
      continue
    fi

    if (( ${#ready_serials[@]} == 1 )); then
      DEVICE_SERIAL="${ready_serials[0]}"
    else
      clear
      print_header
      echo
      printf '%b\n' "  ${WHITE}${MSG_MULTI_TITLE}${RESET}"
      echo
      local i=1
      for s in "${ready_serials[@]}"; do
        local m
        m=$("$ADB_BIN" -s "$s" shell getprop ro.product.model 2>/dev/null | tr -d '\r')
        [[ -z "$m" ]] && m="Unknown"
        printf '%b\n' "    ${CYAN}[${i}]${RESET}  ${m}  ${GRAY}(${s})${RESET}"
        ((i++))
      done
      echo
      read -r -p "  ${MSG_ENTER_NUM}: " dev_pick
      if [[ "$dev_pick" =~ ^[0-9]+$ ]] && (( dev_pick >= 1 && dev_pick <= ${#ready_serials[@]} )); then
        DEVICE_SERIAL="${ready_serials[$((dev_pick - 1))]}"
      else
        continue
      fi
    fi

    DEVICE_BRAND=$("$ADB_BIN" -s "$DEVICE_SERIAL" shell getprop ro.product.manufacturer 2>/dev/null | tr -d '\r')
    DEVICE_MODEL=$("$ADB_BIN" -s "$DEVICE_SERIAL" shell getprop ro.product.model 2>/dev/null | tr -d '\r')
    DEVICE_NAME=$("$ADB_BIN" -s "$DEVICE_SERIAL" shell getprop ro.product.device 2>/dev/null | tr -d '\r')
    DEVICE_ANDROID=$("$ADB_BIN" -s "$DEVICE_SERIAL" shell getprop ro.build.version.release 2>/dev/null | tr -d '\r')
    [[ -z "$DEVICE_BRAND" ]] && DEVICE_BRAND="Unknown"
    [[ -z "$DEVICE_MODEL" ]] && DEVICE_MODEL="Unknown"
    [[ -z "$DEVICE_NAME" ]] && DEVICE_NAME="Unknown"
    [[ -z "$DEVICE_ANDROID" ]] && DEVICE_ANDROID="Unknown"

    clear
    print_header
    echo
    printf '%b\n' "  ${WHITE}${MSG_WELCOME}${RESET}"
    echo
    printf '%b\n' "  ${DARKCYAN}┌────────────────────────────────────────────────────────────────────${RESET}"
    printf '%b\n' "  ${DARKCYAN}│${RESET}  ${MSG_DEV_BRAND}: ${GREEN}${DEVICE_BRAND}${RESET}"
    printf '%b\n' "  ${DARKCYAN}│${RESET}  ${MSG_DEV_MODEL}: ${GREEN}${DEVICE_MODEL}${RESET}"
    printf '%b\n' "  ${DARKCYAN}│${RESET}  ${MSG_DEV_CODE}: ${GREEN}${DEVICE_NAME}${RESET}"
    printf '%b\n' "  ${DARKCYAN}│${RESET}  ${MSG_DEV_ANDR}: ${GREEN}Android ${DEVICE_ANDROID}${RESET}"
    printf '%b\n' "  ${DARKCYAN}│${RESET}  ${MSG_DEV_SER}: ${GRAY}${DEVICE_SERIAL}${RESET}"
    printf '%b\n' "  ${DARKCYAN}│${RESET}  ${MSG_DEV_STAT}: ${GREEN}${MSG_STATUS_OK}${RESET}"
    printf '%b\n' "  ${DARKCYAN}└────────────────────────────────────────────────────────────────────${RESET}"
    pause_key "$MSG_PRESS_CONTINUE"
    return 0
  done
}

exec_uninstall_list() {
  local -a targets=("$@")
  verify_device_state || { check_device; return 1; }
  local total=${#targets[@]} idx=0 cnt_ok=0 cnt_skip=0 cnt_err=0
  echo
  printf '%b\n' "  ${DARKCYAN}======================================================================${RESET}"
  printf '%b\n' "  ${WHITE}${MSG_START_UNINSTALL} (${total})${RESET}"
  printf '%b\n' "  ${DARKCYAN}======================================================================${RESET}"
  for pkg in "${targets[@]}"; do
    ((idx++))
    local out
    out=$("$ADB_BIN" -s "$DEVICE_SERIAL" shell pm uninstall --user 0 "$pkg" 2>&1 | tr -d '\r')
    if grep -qi "Success" <<<"$out"; then
      ((cnt_ok++))
      printf '%b\n' "  ${BADGE_OK} OK ${RESET}   [${idx}/${total}] ${pkg}"
    elif grep -qi "not installed" <<<"$out"; then
      ((cnt_skip++))
      printf '%b\n' "  ${GRAY}[SKIP]${RESET} [${idx}/${total}] ${pkg} (${MSG_NOT_INSTALLED})"
    else
      ((cnt_err++))
      printf '%b\n' "  ${BADGE_ERR} ERR ${RESET}  [${idx}/${total}] ${pkg} ${GRAY}- ${out}${RESET}"
    fi
  done
  echo
  printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
  printf '%b\n' "  ${MSG_SUMMARY}: ${GREEN}${MSG_CNT_OK}: ${cnt_ok}${RESET}  |  ${GRAY}${MSG_CNT_SKIP}: ${cnt_skip}${RESET}  |  ${RED}${MSG_CNT_ERR}: ${cnt_err}${RESET}"
  printf '%b\n' "  ${DARKCYAN}======================================================================${RESET}"
  pause_key
}

exec_renew_list() {
  local -a targets=("$@")
  verify_device_state || { check_device; return 1; }
  local total=${#targets[@]} idx=0 cnt_ok=0 cnt_err=0
  echo
  printf '%b\n' "  ${DARKCYAN}======================================================================${RESET}"
  printf '%b\n' "  ${WHITE}${MSG_START_RENEW} (${total})${RESET}"
  printf '%b\n' "  ${DARKCYAN}======================================================================${RESET}"
  for pkg in "${targets[@]}"; do
    ((idx++))
    local out
    out=$("$ADB_BIN" -s "$DEVICE_SERIAL" shell pm install-existing --user 0 "$pkg" 2>&1 | tr -d '\r')
    if grep -qi "installed for user" <<<"$out"; then
      ((cnt_ok++))
      printf '%b\n' "  ${BADGE_OK} OK ${RESET}  [${idx}/${total}] ${pkg}"
    else
      ((cnt_err++))
      printf '%b\n' "  ${BADGE_ERR} ERR ${RESET} [${idx}/${total}] ${pkg} ${GRAY}- ${out}${RESET}"
    fi
  done
  echo
  printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
  printf '%b\n' "  ${MSG_SUMMARY}: ${GREEN}${MSG_CNT_OK}: ${cnt_ok}${RESET}  |  ${RED}${MSG_CNT_ERR}: ${cnt_err}${RESET}"
  printf '%b\n' "  ${DARKCYAN}======================================================================${RESET}"
  pause_key
}

print_numbered_row() {
  local idx="$1" text="$2" color="${3:-$CYAN}"
  if (( idx < 10 )); then
    printf '%b\n' "    ${color}[${idx}]${RESET}  ${text}"
  else
    printf '%b\n' "   ${color}[${idx}]${RESET}  ${text}"
  fi
}

group_menu() {
  local title="$1"; shift
  local -a pkgs=("$@")
  while true; do
    clear
    print_header
    echo
    printf '%b\n' "  ${WHITE}${MSG_GROUP_LABEL}:${RESET} ${CYAN}${title}${RESET}"
    echo
    if (( ${#pkgs[@]} == 0 )); then
      printf '%b\n' "  ${BADGE_WARN}  ${MSG_BADGE_INFO}  ${RESET} ${YELLOW}${MSG_EMPTY_GROUP}${RESET}"
      pause_key
      return
    fi
    echo "  $MSG_SELECT_UNINSTALL:"
    echo
    local i=1
    for p in "${pkgs[@]}"; do
      print_numbered_row "$i" "$p"
      ((i++))
    done
    echo
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "   ${YELLOW}[99]${RESET}  ${MSG_UNINSTALL_ALL} (${#pkgs[@]})"
    printf '%b\n' "    ${RED}[0]${RESET}  ${MSG_BACK_MAIN}"
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    echo
    read -r -p "  ${MSG_ENTER_NUM}: " ch
    [[ "$ch" == "0" ]] && return
    if [[ "$ch" == "99" ]]; then
      echo
      printf '%b\n' "  ${BADGE_WARN}  ${MSG_BADGE_WARN}  ${RESET} ${YELLOW}${MSG_CONFIRM_ALL_WARN} (${#pkgs[@]})${RESET}"
      read -r -p "  ${MSG_CONFIRM_YN}: " yn
      if [[ "${yn^^}" == "Y" || "${yn^^}" == "YES" ]]; then
        exec_uninstall_list "${pkgs[@]}"
      else
        printf '%b\n' "  ${YELLOW}${MSG_CANCELLED}${RESET}"
        sleep 1.5
      fi
    elif [[ "$ch" =~ ^[0-9]+$ ]] && (( ch >= 1 && ch <= ${#pkgs[@]} )); then
      exec_uninstall_list "${pkgs[$((ch - 1))]}"
    else
      print_bad_input
    fi
  done
}

search_packages_menu() {
  while true; do
    clear
    print_header
    echo
    printf '%b\n' "  ${WHITE}${MSG_SEARCH_TITLE}${RESET}"
    printf '%b\n' "  ${GRAY}${MSG_SEARCH_HINT}${RESET}"
    echo
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "    ${RED}[0]${RESET}  ${MSG_BACK_MAIN}"
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    echo
    read -r -p "  ${MSG_SEARCH_PROMPT}: " q
    [[ "$q" == "0" ]] && return
    [[ -z "$q" ]] && continue

    verify_device_state || { check_device; return; }
    echo
    printf '%b\n' "  ${YELLOW}${MSG_SEARCHING}${RESET}"
    local -a found=() states=()
    while IFS= read -r line; do
      local pkg="${line#package:}"
      if [[ "${pkg,,}" == *"${q,,}"* ]]; then
        found+=("$pkg")
        states+=("ACTIVE")
      fi
    done < <("$ADB_BIN" -s "$DEVICE_SERIAL" shell pm list packages 2>/dev/null | tr -d '\r')

    if (( ${#found[@]} == 0 )); then
      echo
      printf '%b\n' "  ${BADGE_WARN}  ${MSG_BADGE_INFO}  ${RESET} ${YELLOW}${MSG_SEARCH_NONE}${RESET}"
      pause_key
      return
    fi

    clear
    print_header
    echo
    printf '%b\n' "  ${WHITE}${MSG_SEARCH_RESULTS}: "${CYAN}${q}${RESET}${WHITE}" (${MSG_TOTAL_FOUND}: ${#found[@]})${RESET}"
    echo
    local i=1
    for p in "${found[@]}"; do
      print_numbered_row "$i" "$p"
      ((i++))
    done
    echo
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "    ${YELLOW}[1]${RESET}  ${MSG_SEARCH_ACT_INTERACT}"
    printf '%b\n' "    ${RED}[0]${RESET}  ${MSG_BACK_MAIN}"
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    echo
    read -r -p "  ${MSG_ENTER_NUM}: " act
    [[ "$act" != "1" ]] && return

    while true; do
      clear
      print_header
      echo
      printf '%b\n' "  ${WHITE}${MSG_SEARCH_INTERACT_TITLE}: "${CYAN}${q}${RESET}${WHITE}"${RESET}"
      echo
      for (( idx=0; idx<${#found[@]}; idx++ )); do
        local n=$((idx + 1))
        if [[ "${states[$idx]}" == "REMOVED" ]]; then
          print_numbered_row "$n" "${found[$idx]}  [${MSG_TAG_REMOVED}]" "$GRAY"
        else
          print_numbered_row "$n" "${found[$idx]}"
        fi
      done
      echo
      printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
      printf '%b\n' "    ${RED}[0]${RESET}  ${MSG_BACK_MAIN}"
      printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
      echo
      read -r -p "  ${MSG_ENTER_NUM}: " pick
      [[ "$pick" == "0" ]] && return
      if [[ "$pick" =~ ^[0-9]+$ ]] && (( pick >= 1 && pick <= ${#found[@]} )); then
        verify_device_state || { check_device; return; }
        local target="${found[$((pick - 1))]}"
        echo
        local out
        out=$("$ADB_BIN" -s "$DEVICE_SERIAL" shell pm uninstall --user 0 "$target" 2>&1 | tr -d '\r')
        if grep -qi "Success" <<<"$out"; then
          states[$((pick - 1))]="REMOVED"
          printf '%b\n' "  ${BADGE_OK} OK ${RESET}   [1/1] ${target}"
        elif grep -qi "not installed" <<<"$out"; then
          printf '%b\n' "  ${GRAY}[SKIP]${RESET} [1/1] ${target} (${MSG_NOT_INSTALLED})"
        else
          printf '%b\n' "  ${BADGE_ERR} ERR ${RESET}  [1/1] ${target} ${GRAY}- ${out}${RESET}"
        fi
        pause_key
      else
        print_bad_input
      fi
    done
  done
}

custom_uninstall_menu() {
  while true; do
    clear
    print_header
    echo
    printf '%b\n' "  ${WHITE}${MSG_CUSTOM_TITLE}${RESET}"
    echo "  $MSG_CUSTOM_HINT"
    printf '%b\n' "  ${RED}${MSG_CUSTOM_WARN}${RESET}"
    echo
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "    ${RED}[0]${RESET}  ${MSG_BACK_MAIN}"
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    echo
    read -r -p "  ${MSG_PKG_NAME}: " pkg
    [[ "$pkg" == "0" ]] && return
    [[ -z "$pkg" ]] && continue
    echo
    printf '%b\n' "  ${MSG_SELECTED_PKG}: ${YELLOW}${pkg}${RESET}"
    read -r -p "  ${MSG_CONFIRM_YES}: " yn
    if [[ "${yn^^}" == "Y" || "${yn^^}" == "YES" ]]; then
      exec_uninstall_list "$pkg"
      return
    else
      printf '%b\n' "  ${YELLOW}${MSG_CANCELLED}${RESET}"
      pause_key
      return
    fi
  done
}

view_uninstalled_menu() {
  verify_device_state || { check_device; return; }
  clear
  print_header
  echo
  printf '%b\n' "  ${YELLOW}${MSG_SCAN_DELETED}${RESET}"

  local -a deleted=()
  while IFS= read -r line; do
    local pkg="${line#package:}"
    [[ -n "$pkg" ]] && deleted+=("$pkg")
  done < <(grep -Fvx -f <("$ADB_BIN" -s "$DEVICE_SERIAL" shell pm list packages 2>/dev/null | tr -d '\r') <("$ADB_BIN" -s "$DEVICE_SERIAL" shell pm list packages -u 2>/dev/null | tr -d '\r'))

  while true; do
    clear
    print_header
    echo
    printf '%b\n' "  ${WHITE}${MSG_DELETED_TITLE} (${#deleted[@]})${RESET}"
    echo
    if (( ${#deleted[@]} == 0 )); then
      printf '%b\n' "  ${GREEN}${MSG_NO_DELETED}${RESET}"
      pause_key
      return
    fi
    local i=1
    for p in "${deleted[@]}"; do
      print_numbered_row "$i" "$p"
      ((i++))
    done
    echo
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "  ${GRAY}${MSG_MULTI_PICK_HINT}${RESET}"
    printf '%b\n' "   ${YELLOW}[99]${RESET}  ${MSG_RENEW_ALL} (${#deleted[@]})"
    printf '%b\n' "    ${RED}[0]${RESET}  ${MSG_BACK_MAIN}"
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    echo
    read -r -p "  ${MSG_ENTER_NUM}: " ch
    [[ "$ch" == "0" ]] && return
    [[ -z "$ch" ]] && continue
    if [[ "$ch" == "99" ]]; then
      exec_renew_list "${deleted[@]}"
      return
    fi
    local -a chosen=()
    for token in ${ch//,/ }; do
      if [[ "$token" =~ ^[0-9]+$ ]] && (( token >= 1 && token <= ${#deleted[@]} )); then
        chosen+=("${deleted[$((token - 1))]}")
      fi
    done
    if (( ${#chosen[@]} == 0 )); then
      print_bad_input
    else
      exec_renew_list "${chosen[@]}"
      return
    fi
  done
}

renewal_group_selection() {
  local title="$1"; shift
  local -a pkgs=("$@")
  while true; do
    clear
    print_header
    echo
    printf '%b\n' "  ${WHITE}${MSG_RENEW_GRP}:${RESET} ${CYAN}${title}${RESET}"
    echo
    echo "  $MSG_SELECT_RENEW:"
    echo
    local i=1
    for p in "${pkgs[@]}"; do
      print_numbered_row "$i" "$p"
      ((i++))
    done
    echo
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "   ${YELLOW}[99]${RESET}  ${MSG_RENEW_ALL} (${#pkgs[@]})"
    printf '%b\n' "    ${RED}[0]${RESET}  ${MSG_BACK_MAIN}"
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    echo
    read -r -p "  ${MSG_ENTER_NUM}: " ch
    [[ "$ch" == "0" ]] && return
    if [[ "$ch" == "99" ]]; then
      exec_renew_list "${pkgs[@]}"
      return
    elif [[ "$ch" =~ ^[0-9]+$ ]] && (( ch >= 1 && ch <= ${#pkgs[@]} )); then
      exec_renew_list "${pkgs[$((ch - 1))]}"
      return
    else
      print_bad_input
    fi
  done
}

renewal_menu() {
  while true; do
    clear
    print_header
    echo
    printf '%b\n' "  ${WHITE}${MSG_RENEW_TITLE}${RESET}"
    printf '%b\n' "  ${GRAY}${MSG_RENEW_SUB}${RESET}"
    echo
    printf '%b\n' "    ${CYAN}[1]${RESET}  MIUI / HyperOS"
    printf '%b\n' "    ${CYAN}[2]${RESET}  OriginOS"
    printf '%b\n' "    ${CYAN}[3]${RESET}  ColorOS"
    printf '%b\n' "    ${CYAN}[4]${RESET}  RealmeUI"
    printf '%b\n' "    ${CYAN}[5]${RESET}  ${YELLOW}Google Apps${RESET}"
    printf '%b\n' "    ${CYAN}[6]${RESET}  ${MSG_GRP_PREINST}"
    printf '%b\n' "    ${CYAN}[7]${RESET}  ${MSG_GRP_SPYWARE}"
    echo
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "    ${GREEN}[9]${RESET}  ${MSG_RENEW_ALL_DELETED}"
    printf '%b\n' "   ${YELLOW}[50]${RESET}  ${MSG_RENEW_CUSTOM}"
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "    ${RED}[0]${RESET}  ${MSG_BACK_MAIN}"
    echo
    read -r -p "  ${MSG_ENTER_NUM}: " rc
    case "$rc" in
      0) return ;;
      1) renewal_group_selection "MIUI / HyperOS" "${PACKAGES_MIUI_HYPEROS[@]}"; return ;;
      2) renewal_group_selection "OriginOS" "${PACKAGES_ORIGINOS[@]}"; return ;;
      3) renewal_group_selection "ColorOS" "${PACKAGES_COLOROS[@]}"; return ;;
      4) renewal_group_selection "RealmeUI" "${PACKAGES_REALMEUI[@]}"; return ;;
      5) renewal_group_selection "Google Apps" "${PACKAGES_GOOGLE_APPS[@]}"; return ;;
      6) renewal_group_selection "$MSG_GRP_PREINST" "${PACKAGES_PREINSTALLED_APPS[@]}"; return ;;
      7) renewal_group_selection "$MSG_GRP_SPYWARE" "${PACKAGES_SPYWARE[@]}"; return ;;
      9) view_uninstalled_menu; return ;;
      50)
        clear
        print_header
        echo
        printf '%b\n' "  ${WHITE}${MSG_RENEW_CUSTOM}${RESET}"
        echo "  $MSG_CUSTOM_HINT"
        echo
        printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
        printf '%b\n' "    ${RED}[0]${RESET}  ${MSG_BACK_RENEW}"
        printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
        echo
        read -r -p "  ${MSG_PKG_NAME}: " rpkg
        if [[ "$rpkg" != "0" && -n "$rpkg" ]]; then
          exec_renew_list "$rpkg"
          return
        fi
        ;;
      *) print_bad_input ;;
    esac
  done
}

main_menu() {
  while true; do
    clear
    print_header
    echo
    printf '%b\n' "  ${DARKCYAN}┌────────────────────────────────────────────────────────────────────${RESET}"
    printf '%b\n' "  ${DARKCYAN}│${RESET}  ${GRAY}${MSG_ACTIVE_DEV}:${RESET} ${WHITE}${DEVICE_BRAND} ${DEVICE_MODEL}${RESET}   ${GREEN}[${MSG_STATUS_OK}]${RESET}"
    printf '%b\n' "  ${DARKCYAN}└────────────────────────────────────────────────────────────────────${RESET}"
    echo
    printf '%b\n' "  ${WHITE}${MSG_MENU_HEADER}${RESET}"
    echo
    printf '%b\n' "    ${CYAN}[1]${RESET}  MIUI / HyperOS          ${GRAY}(Xiaomi, Redmi, Poco)${RESET}"
    printf '%b\n' "    ${CYAN}[2]${RESET}  OriginOS                ${GRAY}(Vivo, iQOO)${RESET} ${RED}[${MSG_ORIGIN_WARN}]${RESET}"
    printf '%b\n' "    ${CYAN}[3]${RESET}  ColorOS                 ${GRAY}(OPPO, OnePlus)${RESET}"
    printf '%b\n' "    ${CYAN}[4]${RESET}  RealmeUI                ${GRAY}(Realme)${RESET}"
    printf '%b\n' "    ${CYAN}[5]${RESET}  ${YELLOW}Google Apps${RESET}             ${GRAY}(Maps, Chrome, YouTube)${RESET}"
    printf '%b\n' "    ${CYAN}[6]${RESET}  ${MSG_GRP_PREINST}"
    printf '%b\n' "    ${CYAN}[7]${RESET}  ${MSG_GRP_SPYWARE}"
    echo
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "   ${YELLOW}[40]${RESET}  ${MSG_MENU_SEARCH}"
    printf '%b\n' "   ${YELLOW}[50]${RESET}  ${MSG_MENU_CUSTOM}"
    printf '%b\n' "   ${YELLOW}[88]${RESET}  ${MSG_MENU_RENEW}"
    printf '%b\n' "  ${DARKCYAN}----------------------------------------------------------------------${RESET}"
    printf '%b\n' "    ${RED}[0]${RESET}  ${MSG_EXIT}"
    echo
    read -r -p "  ${MSG_ENTER_NUM}: " mc
    case "$mc" in
      0) echo; printf '%b\n' "  ${MSG_GOODBYE}"; exit 0 ;;
      1) group_menu "MIUI / HyperOS" "${PACKAGES_MIUI_HYPEROS[@]}" ;;
      2) group_menu "OriginOS" "${PACKAGES_ORIGINOS[@]}" ;;
      3) group_menu "ColorOS (OPPO / OnePlus)" "${PACKAGES_COLOROS[@]}" ;;
      4) group_menu "RealmeUI" "${PACKAGES_REALMEUI[@]}" ;;
      5) group_menu "Google Apps" "${PACKAGES_GOOGLE_APPS[@]}" ;;
      6) group_menu "$MSG_GRP_PREINST" "${PACKAGES_PREINSTALLED_APPS[@]}" ;;
      7) group_menu "$MSG_GRP_SPYWARE" "${PACKAGES_SPYWARE[@]}" ;;
      40) search_packages_menu ;;
      50) custom_uninstall_menu ;;
      88) renewal_menu ;;
      *) print_bad_input ;;
    esac
  done
}

select_language
check_device
main_menu
