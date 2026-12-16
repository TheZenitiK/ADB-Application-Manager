@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title ADB Application Manager v2.0 by TheZenitiK

rem Switch working directory to script folder (fixes Run-as-Administrator System32 issue)
pushd "%~dp0"

set "APP_VERSION=2.0"
set "AUTHOR=TheZenitiK"

rem --- Dynamic ANSI Color Setup ---
set "ESC="
for /f "delims=" %%E in ('forfiles /p "%~dp0." /m "%~nx0" /c "cmd /c echo 0x1B" 2^>nul') do set "ESC=%%E"
if defined ESC (
    set "GREEN=!ESC![92m"
    set "RED=!ESC![91m"
    set "CYAN=!ESC![96m"
    set "DARKCYAN=!ESC![36m"
    set "BLUE=!ESC![94m"
    set "MAGENTA=!ESC![95m"
    set "YELLOW=!ESC![93m"
    set "GRAY=!ESC![90m"
    set "WHITE=!ESC![97m"
    set "BOLD=!ESC![1m"
    set "BADGE_ERR=!ESC![41;97m"
    set "BADGE_OK=!ESC![42;30m"
    set "BADGE_WARN=!ESC![43;30m"
    set "BADGE_INFO=!ESC![46;30m"
    set "BADGE_VER=!ESC![44;97m"
    set "RESET=!ESC![0m"
) else (
    set "GREEN="
    set "RED="
    set "CYAN="
    set "DARKCYAN="
    set "BLUE="
    set "MAGENTA="
    set "YELLOW="
    set "GRAY="
    set "WHITE="
    set "BOLD="
    set "BADGE_ERR="
    set "BADGE_OK="
    set "BADGE_WARN="
    set "BADGE_INFO="
    set "BADGE_VER="
    set "RESET="
)

rem --- Locate adb.exe (local folder first, then system PATH) ---
set "ADB_BIN="
if exist "%~dp0adb.exe" (
    set "ADB_BIN=adb.exe"
) else (
    where adb.exe >nul 2>&1
    if not errorlevel 1 set "ADB_BIN=adb.exe"
)

if not defined ADB_BIN (
    cls
    call :PRINT_HEADER
    echo.
    echo   %BADGE_ERR%  ERROR / ОШИБКА  %RESET% %RED%adb.exe not found / Не найден adb.exe%RESET%
    echo.
    echo   EN: Place adb.exe, AdbWinApi.dll, and AdbWinUsbApi.dll next to
    echo       this script ^(Android SDK Platform-Tools^), or add ADB to PATH.
    echo.
    echo   RU: Поместите adb.exe, AdbWinApi.dll и AdbWinUsbApi.dll в папку
    echo       со скриптом ^(Android SDK Platform-Tools^) или добавьте в PATH.
    echo.
    pause
    goto END_FAIL
)

rem --- Package Lists (v2.0) ---
rem 1. MIUI and HyperOS
set "PACKAGES_MIUI_HYPEROS=com.miui.player com.miui.browser com.miui.videoplayer com.facebook.appmanager com.netflix.mediaclient com.amazon.mShop.android.client com.mipay.in com.xiaomi.mipicks com.xiaomi.gamebox com.xiaomi.wallpaper.carousel com.xiaomi.shareme com.miui.notes com.miui.weather com.miui.music com.miui.fmradio com.miui.coins com.miui.daemon com.miui.compass com.miui.remote com.miui.analytics com.miui.msa.global com.miui.hybrid com.miui.hybrid.accessory com.miui.yellowpage com.miui.bugreport com.miui.miservice com.xiaomi.glgm com.mi.globalminusscreen com.mi.health com.xiaomi.payment"

rem 2. OriginOS
set "PACKAGES_ORIGINOS=com.bbk.appstore com.vivo.compass com.vivo.browser com.vivo.globalsearch com.vivo.weather com.vivo.blum.ai com.vivo.wallet com.vivo.calculator com.vivo.filemanager com.vivo.music com.vivo.gallery com.vivo.game com.vivo.email com.vivo.health com.vivo.hiboard com.vivo.magazine com.vivo.tips com.vivo.easyshare com.vivo.video"

rem 3. ColorOS (OPPO and OnePlus)
set "PACKAGES_COLOROS=com.oppo.market com.coloros.weather.service com.oneplus.calculator com.coloros.browser com.oppo.browser com.heytap.browser com.oppo.music com.heytap.music com.coloros.filemanager com.heytap.pictorial com.heytap.cloud com.coloros.gamespace com.oplus.games com.nearme.gamecenter com.coloros.compass2 com.coloros.kidsmode com.coloros.video com.oppo.quicksearchbox com.finshell.fin"

rem 4. RealmeUI
set "PACKAGES_REALMEUI=com.heytap.market com.realmepay.in com.realme.calendar com.oplus.music com.heytap.music com.coloros.assistantscreen com.heytap.browser com.facebook.system com.facebook.services com.heytap.themestore com.heytap.pictorial com.heytap.cloud com.oplus.games com.nearme.gamecenter com.realme.link com.realme.wellbeing com.realme.movieshot com.coloros.compass2 com.oppo.quicksearchbox com.finshell.fin"

rem 5. Google Apps
set "PACKAGES_GOOGLE_APPS=com.google.android.apps.tachyon com.google.android.apps.one com.google.android.apps.maps com.google.android.music com.google.android.videos com.android.chrome com.google.android.gm com.google.android.youtube com.google.android.gms.location.devicehealth com.google.android.projection.gearhead com.google.android.apps.wellbeing com.google.android.googlequicksearchbox com.google.android.calendar com.google.android.apps.photos com.google.android.apps.lens com.google.android.apps.safetyhub com.google.android.marvin.talkback com.google.android.apps.restore com.google.android.apps.nbu.files com.google.android.apps.magazines"

rem 6. Pre-installed Regional / Social Apps
set "PACKAGES_PREINSTALLED_APPS=ru.oneme.app com.yandex.browser com.yandex.searchapp ru.yandex.yandexmaps com.yandex.disk ru.yandex.mail com.yandex.music ru.yandex.weather ru.yandex.delivery com.yandex.studio ru.yandex.androidkeyboard com.vkontakte.android com.vk.vkvideo ru.odnoklassniki ru.mail ru.mail.marusia ru.rustore ru.dublgis.dgismobile ru.dublgis ru.mirpay ru.rostel com.zen.android ru.rutube.app ru.litres.android com.ncloudtech.cloudoffice ru.crpt.mark com.kaspersky.mobile com.facebook.katana com.instagram.android com.tencent.mm com.zhiliaoapp.musically com.zhiliaoapp.musically.lite com.alibaba.intl.android.apps.library com.sina.weibo com.xender com.tencent.mobileqq com.baidu.searchbox com.huawei.appgallery"

rem 7. Spyware, Adware and Trackers
set "PACKAGES_SPYWARE=com.adups.fota com.adups.fota.sysoper com.fw.upgrade.sysoper com.redstone.ota.ui com.ironsource.appcloud.oobe com.ironsource.appcloud.oobe.hife com.aura.oobe.solutions com.digitalturbine.ignite com.dti.folderlauncher com.taboola.mip com.glance.internet com.cleanmaster.mguard com.cleanmaster.security com.cootek.smartinputv5 com.emoji.keyboard.touchpal com.qihoo360.mobilesafe com.mediatek.mtklogger com.transsion.aha.games com.transsion.palmstore com.nearme.statistics.rom com.heytap.mcs com.huawei.bd com.huawei.hiview com.android.providers.partnerbookmarks com.mspy com.flexispy com.spyzie com.kidsguard com.cocospy com.ikeymonitor com.xnspy com.thetruthspy com.retina.x com.hoverwatch com.spyera com.spyeraagent com.mobistealth com.spybubble com.spyic"

set "LANG_CODE=EN"
goto SELECT_LANGUAGE

rem ================================================================
rem  LANGUAGE SELECTION
rem ================================================================
:SELECT_LANGUAGE
cls
call :PRINT_HEADER
echo.
echo   Select interface language / Выберите язык интерфейса:
echo.
echo     %CYAN%[1]%RESET% English
echo     %CYAN%[2]%RESET% Русский
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo     %GRAY%[0] Exit / Выход%RESET%
echo.
set "LANG_CHOICE="
set /p "LANG_CHOICE=  Choice / Выбор: "
if defined LANG_CHOICE set "LANG_CHOICE=!LANG_CHOICE:"=!"
if "!LANG_CHOICE!"=="0" goto END
if "!LANG_CHOICE!"=="1" (
    set "LANG_CODE=EN"
    call :APPLY_LANG
    goto CHECK_DEVICE
)
if "!LANG_CHOICE!"=="2" (
    set "LANG_CODE=RU"
    call :APPLY_LANG
    goto CHECK_DEVICE
)
goto SELECT_LANGUAGE

rem ================================================================
rem  DEVICE DETECTION & WELCOME SCREEN
rem ================================================================
:CHECK_DEVICE
cls
call :PRINT_HEADER
echo.
echo   %YELLOW%!MSG_SCANNING!%RESET%
%ADB_BIN% start-server >nul 2>&1

set "DEV_COUNT=0"
set "UNAUTH_COUNT=0"
set "OFFLINE_COUNT=0"
set "UNAUTH_SERIAL="
set "OFFLINE_SERIAL="
set "DEVICE_SERIAL="

for /f "skip=1 tokens=1,2" %%A in ('%ADB_BIN% devices 2^>nul') do (
    if "%%B"=="device" (
        set /a DEV_COUNT+=1
        set "DEV_SERIAL_!DEV_COUNT!=%%A"
    ) else if "%%B"=="unauthorized" (
        set /a UNAUTH_COUNT+=1
        set "UNAUTH_SERIAL=%%A"
    ) else if "%%B"=="offline" (
        set /a OFFLINE_COUNT+=1
        set "OFFLINE_SERIAL=%%A"
    )
)

if !DEV_COUNT! EQU 0 goto DEVICE_NOT_READY
if !DEV_COUNT! EQU 1 (
    set "DEVICE_SERIAL=!DEV_SERIAL_1!"
    goto SHOW_WELCOME
)

rem Multiple devices connected
cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_MULTI_TITLE!%RESET%
echo.
for /l %%I in (1,1,!DEV_COUNT!) do (
    set "TMP_S=!DEV_SERIAL_%%I!"
    set "TMP_M="
    for /f "usebackq delims=" %%M in (`%ADB_BIN% -s !TMP_S! shell getprop ro.product.model 2^>nul`) do set "TMP_M=%%M"
    if not defined TMP_M set "TMP_M=Unknown"
    echo     %CYAN%[%%I]%RESET% !TMP_M!  %GRAY%^(!TMP_S!^)%RESET%
)
echo.
set "DEV_PICK="
set /p "DEV_PICK=  !MSG_ENTER_NUM!: "
if defined DEV_PICK set "DEV_PICK=!DEV_PICK:"=!"
for /l %%I in (1,1,!DEV_COUNT!) do (
    if "!DEV_PICK!"=="%%I" set "DEVICE_SERIAL=!DEV_SERIAL_%%I!"
)
if not defined DEVICE_SERIAL goto CHECK_DEVICE

:SHOW_WELCOME
set "DEVICE_BRAND=Unknown"
set "DEVICE_MODEL=Unknown"
set "DEVICE_NAME=Unknown"
set "DEVICE_ANDROID=Unknown"
for /f "usebackq delims=" %%B in (`%ADB_BIN% -s !DEVICE_SERIAL! shell getprop ro.product.manufacturer 2^>nul`) do set "DEVICE_BRAND=%%B"
for /f "usebackq delims=" %%M in (`%ADB_BIN% -s !DEVICE_SERIAL! shell getprop ro.product.model 2^>nul`) do set "DEVICE_MODEL=%%M"
for /f "usebackq delims=" %%N in (`%ADB_BIN% -s !DEVICE_SERIAL! shell getprop ro.product.device 2^>nul`) do set "DEVICE_NAME=%%N"
for /f "usebackq delims=" %%V in (`%ADB_BIN% -s !DEVICE_SERIAL! shell getprop ro.build.version.release 2^>nul`) do set "DEVICE_ANDROID=%%V"

cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_WELCOME!%RESET%
echo.
echo   %DARKCYAN%┌────────────────────────────────────────────────────────────────────%RESET%
echo   %DARKCYAN%│%RESET%  !MSG_DEV_BRAND!: %GREEN%!DEVICE_BRAND!%RESET%
echo   %DARKCYAN%│%RESET%  !MSG_DEV_MODEL!: %GREEN%!DEVICE_MODEL!%RESET%
echo   %DARKCYAN%│%RESET%  !MSG_DEV_CODE!: %GREEN%!DEVICE_NAME!%RESET%
echo   %DARKCYAN%│%RESET%  !MSG_DEV_ANDR!: %GREEN%Android !DEVICE_ANDROID!%RESET%
echo   %DARKCYAN%│%RESET%  !MSG_DEV_SER!: %GRAY%!DEVICE_SERIAL!%RESET%
echo   %DARKCYAN%│%RESET%  !MSG_DEV_STAT!: %GREEN%!MSG_STATUS_OK!%RESET%
echo   %DARKCYAN%└────────────────────────────────────────────────────────────────────%RESET%
echo.
echo   %CYAN%!MSG_PRESS_CONTINUE!%RESET%
pause >nul
goto MAIN_MENU

:DEVICE_NOT_READY
cls
call :PRINT_HEADER
echo.
if !UNAUTH_COUNT! GTR 0 (
    echo   %BADGE_WARN%  UNAUTHORIZED  %RESET% %YELLOW%!MSG_UNAUTH_TITLE!%RESET%
    echo.
    echo     !MSG_UNAUTH_TIP1!
    echo     !MSG_UNAUTH_TIP2!
) else if !OFFLINE_COUNT! GTR 0 (
    echo   %BADGE_ERR%  OFFLINE  %RESET% %RED%!MSG_OFFLINE_TITLE!%RESET%
    echo.
    echo     !MSG_OFFLINE_TIP!
) else (
    echo   %BADGE_ERR%  !MSG_BADGE_NODEV!  %RESET% %RED%!MSG_NO_DEV_TITLE!%RESET%
    echo.
    echo     !MSG_NO_DEV_TIP1!
    echo     !MSG_NO_DEV_TIP2!
    echo     !MSG_NO_DEV_TIP3!
)
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo   %CYAN%!MSG_PRESS_SPACE_RETRY!%RESET%
pause >nul
goto CHECK_DEVICE

rem ================================================================
rem  MAIN MENU
rem ================================================================
:MAIN_MENU
cls
call :PRINT_HEADER
echo.
echo   %DARKCYAN%┌────────────────────────────────────────────────────────────────────%RESET%
echo   %DARKCYAN%│%RESET%  %GRAY%!MSG_ACTIVE_DEV!:%RESET% %WHITE%!DEVICE_BRAND! !DEVICE_MODEL!%RESET%   %GREEN%[!MSG_STATUS_OK!]%RESET%
echo   %DARKCYAN%└────────────────────────────────────────────────────────────────────%RESET%
echo.
echo   %WHITE%!MSG_MENU_HEADER!%RESET%
echo.
echo     %CYAN%[1]%RESET%  MIUI / HyperOS          %GRAY%^(Xiaomi, Redmi, Poco^)%RESET%
echo     %CYAN%[2]%RESET%  OriginOS                %GRAY%^(Vivo, iQOO^)%RESET% %RED%[!MSG_ORIGIN_WARN!]%RESET%
echo     %CYAN%[3]%RESET%  ColorOS                 %GRAY%^(OPPO, OnePlus^)%RESET%
echo     %CYAN%[4]%RESET%  RealmeUI                %GRAY%^(Realme^)%RESET%
echo     %CYAN%[5]%RESET%  %YELLOW%Google Apps%RESET%             %GRAY%^(Maps, Chrome, YouTube^)%RESET%
echo     %CYAN%[6]%RESET%  !MSG_GRP_PREINST!
echo     %CYAN%[7]%RESET%  !MSG_GRP_SPYWARE!
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo    %YELLOW%[40]%RESET%  !MSG_MENU_SEARCH!
echo    %YELLOW%[50]%RESET%  !MSG_MENU_CUSTOM!
echo    %YELLOW%[88]%RESET%  !MSG_MENU_RENEW!
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo     %RED%[0]%RESET%  !MSG_EXIT!
echo.
set "MAIN_CHOICE="
set /p "MAIN_CHOICE=  !MSG_ENTER_NUM!: "
if defined MAIN_CHOICE set "MAIN_CHOICE=!MAIN_CHOICE:"=!"
if not defined MAIN_CHOICE goto MAIN_MENU

if "!MAIN_CHOICE!"=="0" goto END
if "!MAIN_CHOICE!"=="1" (
    set "CURRENT_OS_NAME=MIUI / HyperOS"
    set "CURRENT_PACKAGES=!PACKAGES_MIUI_HYPEROS!"
    goto GROUP_MENU
)
if "!MAIN_CHOICE!"=="2" (
    set "CURRENT_OS_NAME=OriginOS"
    set "CURRENT_PACKAGES=!PACKAGES_ORIGINOS!"
    goto GROUP_MENU
)
if "!MAIN_CHOICE!"=="3" (
    set "CURRENT_OS_NAME=ColorOS (OPPO / OnePlus)"
    set "CURRENT_PACKAGES=!PACKAGES_COLOROS!"
    goto GROUP_MENU
)
if "!MAIN_CHOICE!"=="4" (
    set "CURRENT_OS_NAME=RealmeUI"
    set "CURRENT_PACKAGES=!PACKAGES_REALMEUI!"
    goto GROUP_MENU
)
if "!MAIN_CHOICE!"=="5" (
    set "CURRENT_OS_NAME=Google Apps"
    set "CURRENT_PACKAGES=!PACKAGES_GOOGLE_APPS!"
    goto GROUP_MENU
)
if "!MAIN_CHOICE!"=="6" (
    set "CURRENT_OS_NAME=!MSG_GRP_PREINST!"
    set "CURRENT_PACKAGES=!PACKAGES_PREINSTALLED_APPS!"
    goto GROUP_MENU
)
if "!MAIN_CHOICE!"=="7" (
    set "CURRENT_OS_NAME=!MSG_GRP_SPYWARE!"
    set "CURRENT_PACKAGES=!PACKAGES_SPYWARE!"
    goto GROUP_MENU
)
if "!MAIN_CHOICE!"=="40" goto SEARCH_PACKAGES_MENU
if "!MAIN_CHOICE!"=="50" goto CUSTOM_UNINSTALL_MENU
if "!MAIN_CHOICE!"=="88" goto RENEWAL_MENU

call :PRINT_BAD_INPUT
goto MAIN_MENU

rem ================================================================
rem  SEARCH & INTERACTIVE UNINSTALL ON DEVICE (40)
rem ================================================================
:SEARCH_PACKAGES_MENU
cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_SEARCH_TITLE!%RESET%
echo   %GRAY%!MSG_SEARCH_HINT!%RESET%
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo     %RED%[0]%RESET% !MSG_BACK_MAIN!
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo.
set "SEARCH_Q="
set /p "SEARCH_Q=  !MSG_SEARCH_PROMPT!: "
if defined SEARCH_Q set "SEARCH_Q=!SEARCH_Q:"=!"
if "!SEARCH_Q!"=="0" goto MAIN_MENU
if not defined SEARCH_Q goto SEARCH_PACKAGES_MENU

call :VERIFY_DEVICE_STATE
if errorlevel 1 goto CHECK_DEVICE

echo.
echo   %YELLOW%!MSG_SEARCHING!%RESET%
set "FOUND_ANY=0"
for /f "usebackq tokens=1* delims=:" %%A in (`%ADB_BIN% -s !DEVICE_SERIAL! shell pm list packages 2^>nul`) do (
    set "PKG_ITEM=%%B"
    if defined PKG_ITEM (
        echo(!PKG_ITEM!| findstr /i /c:"!SEARCH_Q!" >nul
        if not errorlevel 1 (
            set /a FOUND_ANY+=1
            set "FOUND_PKG_!FOUND_ANY!=!PKG_ITEM!"
            set "FOUND_STATE_!FOUND_ANY!=ACTIVE"
        )
    )
)

if !FOUND_ANY! EQU 0 (
    echo.
    echo   %BADGE_WARN%  !MSG_BADGE_INFO!  %RESET% %YELLOW%!MSG_SEARCH_NONE!%RESET%
    echo.
    pause
    goto MAIN_MENU
)

cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_SEARCH_RESULTS!: "%CYAN%!SEARCH_Q!%RESET%%WHITE%" ^(!MSG_TOTAL_FOUND!: !FOUND_ANY!^)%RESET%
echo.
for /l %%I in (1,1,!FOUND_ANY!) do (
    if %%I LSS 10 (
        echo     %CYAN%[%%I]%RESET%  !FOUND_PKG_%%I!
    ) else (
        echo    %CYAN%[%%I]%RESET%  !FOUND_PKG_%%I!
    )
)
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo     %YELLOW%[1]%RESET%  !MSG_SEARCH_ACT_INTERACT!
echo     %RED%[0]%RESET%  !MSG_BACK_MAIN!
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo.
set "SEARCH_ACT="
set /p "SEARCH_ACT=  !MSG_ENTER_NUM!: "
if defined SEARCH_ACT set "SEARCH_ACT=!SEARCH_ACT:"=!"
if "!SEARCH_ACT!"=="1" goto SEARCH_INTERACT
goto MAIN_MENU

:SEARCH_INTERACT
cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_SEARCH_INTERACT_TITLE!: "%CYAN%!SEARCH_Q!%RESET%%WHITE%"%RESET%
echo.
for /l %%I in (1,1,!FOUND_ANY!) do (
    if %%I LSS 10 (
        if "!FOUND_STATE_%%I!"=="REMOVED" (
            echo     %GRAY%[%%I]  !FOUND_PKG_%%I!  [!MSG_TAG_REMOVED!]%RESET%
        ) else (
            echo     %CYAN%[%%I]%RESET%  !FOUND_PKG_%%I!
        )
    ) else (
        if "!FOUND_STATE_%%I!"=="REMOVED" (
            echo    %GRAY%[%%I]  !FOUND_PKG_%%I!  [!MSG_TAG_REMOVED!]%RESET%
        ) else (
            echo    %CYAN%[%%I]%RESET%  !FOUND_PKG_%%I!
        )
    )
)
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo     %RED%[0]%RESET%  !MSG_BACK_MAIN!
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo.
set "PICK_FOUND="
set /p "PICK_FOUND=  !MSG_ENTER_NUM!: "
if defined PICK_FOUND set "PICK_FOUND=!PICK_FOUND:"=!"
if "!PICK_FOUND!"=="0" goto MAIN_MENU
if not defined PICK_FOUND goto SEARCH_INTERACT

set "IS_VALID_FOUND=0"
for /l %%N in (1,1,!FOUND_ANY!) do (
    if "!PICK_FOUND!"=="%%N" set "IS_VALID_FOUND=1"
)
if "!IS_VALID_FOUND!"=="0" (
    call :PRINT_BAD_INPUT
    goto SEARCH_INTERACT
)

call :VERIFY_DEVICE_STATE
if errorlevel 1 goto CHECK_DEVICE

set "CUR_TARGET=!FOUND_PKG_%PICK_FOUND%!"
echo.
call :EXEC_UNINSTALL_ONE "!CUR_TARGET!" 1 1
if "!LAST_OP_OK!"=="1" set "FOUND_STATE_!PICK_FOUND!=REMOVED"
echo.
pause
goto SEARCH_INTERACT

rem ================================================================
rem  CUSTOM PACKAGE UNINSTALL (50)
rem ================================================================
:CUSTOM_UNINSTALL_MENU
cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_CUSTOM_TITLE!%RESET%
echo   !MSG_CUSTOM_HINT!
echo   %RED%!MSG_CUSTOM_WARN!%RESET%
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo     %RED%[0]%RESET% !MSG_BACK_MAIN!
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo.
set "CUSTOM_PACKAGE_NAME="
set /p "CUSTOM_PACKAGE_NAME=  !MSG_PKG_NAME!: "
if defined CUSTOM_PACKAGE_NAME set "CUSTOM_PACKAGE_NAME=!CUSTOM_PACKAGE_NAME:"=!"
if "!CUSTOM_PACKAGE_NAME!"=="0" goto MAIN_MENU
if not defined CUSTOM_PACKAGE_NAME goto CUSTOM_UNINSTALL_MENU

echo.
echo   !MSG_SELECTED_PKG!: %YELLOW%!CUSTOM_PACKAGE_NAME!%RESET%
set "CONFIRMATION="
set /p "CONFIRMATION=  !MSG_CONFIRM_YES!: "
if defined CONFIRMATION set "CONFIRMATION=!CONFIRMATION:"=!"
if /i "!CONFIRMATION!"=="Y" goto RUN_CUSTOM_UNINSTALL
if /i "!CONFIRMATION!"=="YES" goto RUN_CUSTOM_UNINSTALL
echo   %YELLOW%!MSG_CANCELLED!%RESET%
pause
goto MAIN_MENU

:RUN_CUSTOM_UNINSTALL
set "TARGET_PACKAGES=!CUSTOM_PACKAGE_NAME!"
set "RETURN_TARGET=MAIN_MENU"
goto UNINSTALL_START

rem ================================================================
rem  GROUP MENU (UNINSTALL)
rem ================================================================
:GROUP_MENU
cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_GROUP_LABEL!:%RESET% %CYAN%!CURRENT_OS_NAME!%RESET%
echo.
if not defined CURRENT_PACKAGES (
    echo   %BADGE_WARN%  !MSG_BADGE_INFO!  %RESET% %YELLOW%!MSG_EMPTY_GROUP!%RESET%
    echo.
    pause
    goto MAIN_MENU
)
echo   !MSG_SELECT_UNINSTALL!:
echo.
set "COUNT=0"
for %%P in (!CURRENT_PACKAGES!) do (
    set /a COUNT+=1
    set "PACKAGE_!COUNT!=%%P"
    if !COUNT! LSS 10 (
        echo     %CYAN%[!COUNT!]%RESET%  %%P
    ) else (
        echo    %CYAN%[!COUNT!]%RESET%  %%P
    )
)
set "TOTAL_PACKAGES=!COUNT!"
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo    %YELLOW%[99]%RESET%  !MSG_UNINSTALL_ALL! ^(!TOTAL_PACKAGES!^)
echo     %RED%[0]%RESET%  !MSG_BACK_MAIN!
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo.
set "CHOICE="
set /p "CHOICE=  !MSG_ENTER_NUM!: "
if defined CHOICE set "CHOICE=!CHOICE:"=!"
if "!CHOICE!"=="0" goto MAIN_MENU

if "!CHOICE!"=="99" (
    echo.
    echo   %BADGE_WARN%  !MSG_BADGE_WARN!  %RESET% %YELLOW%!MSG_CONFIRM_ALL_WARN! ^(!TOTAL_PACKAGES!^)%RESET%
    set "ALL_CONFIRM="
    set /p "ALL_CONFIRM=  !MSG_CONFIRM_YN!: "
    if defined ALL_CONFIRM set "ALL_CONFIRM=!ALL_CONFIRM:"=!"
    if /i "!ALL_CONFIRM!"=="Y" (
        set "TARGET_PACKAGES=!CURRENT_PACKAGES!"
        set "RETURN_TARGET=GROUP_MENU"
        goto UNINSTALL_START
    )
    if /i "!ALL_CONFIRM!"=="YES" (
        set "TARGET_PACKAGES=!CURRENT_PACKAGES!"
        set "RETURN_TARGET=GROUP_MENU"
        goto UNINSTALL_START
    )
    echo   %YELLOW%!MSG_CANCELLED!%RESET%
    timeout /t 2 >nul
    goto GROUP_MENU
)

set "IS_VALID_NUM=0"
for /l %%N in (1,1,!TOTAL_PACKAGES!) do (
    if "!CHOICE!"=="%%N" set "IS_VALID_NUM=1"
)
if "!IS_VALID_NUM!"=="1" (
    set "TARGET_PACKAGES=!PACKAGE_%CHOICE%!"
    set "RETURN_TARGET=GROUP_MENU"
    goto UNINSTALL_START
)

call :PRINT_BAD_INPUT
goto GROUP_MENU

rem ================================================================
rem  UNINSTALL EXECUTION
rem ================================================================
:UNINSTALL_START
call :VERIFY_DEVICE_STATE
if errorlevel 1 goto CHECK_DEVICE

set "BATCH_TOTAL=0"
for %%P in (!TARGET_PACKAGES!) do set /a BATCH_TOTAL+=1

echo.
echo   %DARKCYAN%======================================================================%RESET%
echo   %WHITE%!MSG_START_UNINSTALL! ^(!BATCH_TOTAL!^)%RESET%
echo   %DARKCYAN%======================================================================%RESET%

set "IDX=0"
set "CNT_OK=0"
set "CNT_SKIP=0"
set "CNT_ERR=0"

for %%P in (!TARGET_PACKAGES!) do (
    set /a IDX+=1
    call :EXEC_UNINSTALL_ONE "%%P" !IDX! !BATCH_TOTAL!
)

echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo   !MSG_SUMMARY!: %GREEN%!MSG_CNT_OK!: !CNT_OK!%RESET%  ^|  %GRAY%!MSG_CNT_SKIP!: !CNT_SKIP!%RESET%  ^|  %RED%!MSG_CNT_ERR!: !CNT_ERR!%RESET%
echo   %DARKCYAN%======================================================================%RESET%
pause
goto !RETURN_TARGET!

rem ================================================================
rem  RENEWAL MENU (88)
rem ================================================================
:RENEWAL_MENU
cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_RENEW_TITLE!%RESET%
echo   %GRAY%!MSG_RENEW_SUB!%RESET%
echo.
echo     %CYAN%[1]%RESET%  MIUI / HyperOS
echo     %CYAN%[2]%RESET%  OriginOS
echo     %CYAN%[3]%RESET%  ColorOS
echo     %CYAN%[4]%RESET%  RealmeUI
echo     %CYAN%[5]%RESET%  %YELLOW%Google Apps%RESET%
echo     %CYAN%[6]%RESET%  !MSG_GRP_PREINST!
echo     %CYAN%[7]%RESET%  !MSG_GRP_SPYWARE!
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo     %GREEN%[9]%RESET%  !MSG_RENEW_ALL_DELETED!
echo    %YELLOW%[50]%RESET%  !MSG_RENEW_CUSTOM!
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo     %RED%[0]%RESET%  !MSG_BACK_MAIN!
echo.
set "RENEWAL_CHOICE="
set /p "RENEWAL_CHOICE=  !MSG_ENTER_NUM!: "
if defined RENEWAL_CHOICE set "RENEWAL_CHOICE=!RENEWAL_CHOICE:"=!"
if "!RENEWAL_CHOICE!"=="0" goto MAIN_MENU
if "!RENEWAL_CHOICE!"=="1" ( set "CURRENT_OS_NAME=MIUI / HyperOS" & set "CURRENT_PACKAGES=!PACKAGES_MIUI_HYPEROS!" & goto RENEWAL_GROUP_SELECTION )
if "!RENEWAL_CHOICE!"=="2" ( set "CURRENT_OS_NAME=OriginOS" & set "CURRENT_PACKAGES=!PACKAGES_ORIGINOS!" & goto RENEWAL_GROUP_SELECTION )
if "!RENEWAL_CHOICE!"=="3" ( set "CURRENT_OS_NAME=ColorOS" & set "CURRENT_PACKAGES=!PACKAGES_COLOROS!" & goto RENEWAL_GROUP_SELECTION )
if "!RENEWAL_CHOICE!"=="4" ( set "CURRENT_OS_NAME=RealmeUI" & set "CURRENT_PACKAGES=!PACKAGES_REALMEUI!" & goto RENEWAL_GROUP_SELECTION )
if "!RENEWAL_CHOICE!"=="5" ( set "CURRENT_OS_NAME=Google Apps" & set "CURRENT_PACKAGES=!PACKAGES_GOOGLE_APPS!" & goto RENEWAL_GROUP_SELECTION )
if "!RENEWAL_CHOICE!"=="6" ( set "CURRENT_OS_NAME=!MSG_GRP_PREINST!" & set "CURRENT_PACKAGES=!PACKAGES_PREINSTALLED_APPS!" & goto RENEWAL_GROUP_SELECTION )
if "!RENEWAL_CHOICE!"=="7" ( set "CURRENT_OS_NAME=!MSG_GRP_SPYWARE!" & set "CURRENT_PACKAGES=!PACKAGES_SPYWARE!" & goto RENEWAL_GROUP_SELECTION )
if "!RENEWAL_CHOICE!"=="9" goto VIEW_UNINSTALLED
if "!RENEWAL_CHOICE!"=="50" goto RENEW_CUSTOM_MENU
call :PRINT_BAD_INPUT
goto RENEWAL_MENU

:RENEW_CUSTOM_MENU
cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_RENEW_CUSTOM!%RESET%
echo   !MSG_CUSTOM_HINT!
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo     %RED%[0]%RESET% !MSG_BACK_RENEW!
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo.
set "RENEW_PKG="
set /p "RENEW_PKG=  !MSG_PKG_NAME!: "
if defined RENEW_PKG set "RENEW_PKG=!RENEW_PKG:"=!"
if "!RENEW_PKG!"=="0" goto RENEWAL_MENU
if not defined RENEW_PKG goto RENEW_CUSTOM_MENU
set "TARGET_PACKAGES=!RENEW_PKG!"
goto RENEWAL_START

rem ================================================================
rem  VIEW ALL UNINSTALLED PACKAGES FOR USER 0 & MULTI-RESTORE (88 -> 9)
rem ================================================================
:VIEW_UNINSTALLED
call :VERIFY_DEVICE_STATE
if errorlevel 1 goto CHECK_DEVICE

cls
call :PRINT_HEADER
echo.
echo   %YELLOW%!MSG_SCAN_DELETED!%RESET%

set "TMP_INST=%TEMP%\adb_inst_%RANDOM%.tmp"
set "TMP_ALL=%TEMP%\adb_all_%RANDOM%.tmp"
set "TMP_DIFF=%TEMP%\adb_diff_%RANDOM%.tmp"

%ADB_BIN% -s !DEVICE_SERIAL! shell pm list packages > "!TMP_INST!" 2>nul
%ADB_BIN% -s !DEVICE_SERIAL! shell pm list packages -u > "!TMP_ALL!" 2>nul

set "UNINST_TOTAL=0"
set "INST_SIZE=0"
for %%F in ("!TMP_INST!") do set "INST_SIZE=%%~zF"
if !INST_SIZE! GTR 0 if exist "!TMP_ALL!" (
    findstr /v /x /g:"!TMP_INST!" "!TMP_ALL!" > "!TMP_DIFF!" 2>nul
    for /f "usebackq tokens=1* delims=:" %%A in ("!TMP_DIFF!") do (
        set "UPKG=%%B"
        if defined UPKG (
            set /a UNINST_TOTAL+=1
            set "UNINST_PKG_!UNINST_TOTAL!=!UPKG!"
        )
    )
)
del /q "!TMP_INST!" "!TMP_ALL!" "!TMP_DIFF!" 2>nul

:VIEW_UNINSTALLED_LIST
cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_DELETED_TITLE! ^(!UNINST_TOTAL!^)%RESET%
echo.
if !UNINST_TOTAL! EQU 0 (
    echo   %GREEN%!MSG_NO_DELETED!%RESET%
    echo.
    pause
    goto MAIN_MENU
)

for /l %%I in (1,1,!UNINST_TOTAL!) do (
    if %%I LSS 10 (
        echo     %CYAN%[%%I]%RESET%  !UNINST_PKG_%%I!
    ) else (
        echo    %CYAN%[%%I]%RESET%  !UNINST_PKG_%%I!
    )
)
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo   %GRAY%!MSG_MULTI_PICK_HINT!%RESET%
echo    %YELLOW%[99]%RESET%  !MSG_RENEW_ALL! ^(!UNINST_TOTAL!^)
echo     %RED%[0]%RESET%  !MSG_BACK_MAIN!
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo.
set "UNINST_CHOICE="
set /p "UNINST_CHOICE=  !MSG_ENTER_NUM!: "
if defined UNINST_CHOICE set "UNINST_CHOICE=!UNINST_CHOICE:"=!"
if "!UNINST_CHOICE!"=="0" goto MAIN_MENU
if not defined UNINST_CHOICE goto VIEW_UNINSTALLED_LIST

if "!UNINST_CHOICE!"=="99" (
    set "TARGET_PACKAGES="
    for /l %%N in (1,1,!UNINST_TOTAL!) do set "TARGET_PACKAGES=!TARGET_PACKAGES! !UNINST_PKG_%%N!"
    goto RENEWAL_START
)

set "PICK_LIST=!UNINST_CHOICE:,= !"
set "TARGET_PACKAGES="
for %%K in (!PICK_LIST!) do (
    for /l %%N in (1,1,!UNINST_TOTAL!) do (
        if "%%K"=="%%N" (
            set "TARGET_PACKAGES=!TARGET_PACKAGES! !UNINST_PKG_%%N!"
        )
    )
)
if not defined TARGET_PACKAGES (
    call :PRINT_BAD_INPUT
    goto VIEW_UNINSTALLED_LIST
)
goto RENEWAL_START

:RENEWAL_GROUP_SELECTION
cls
call :PRINT_HEADER
echo.
echo   %WHITE%!MSG_RENEW_GRP!:%RESET% %CYAN%!CURRENT_OS_NAME!%RESET%
echo.
echo   !MSG_SELECT_RENEW!:
echo.
set "COUNT=0"
for %%P in (!CURRENT_PACKAGES!) do (
    set /a COUNT+=1
    set "PACKAGE_RENEWAL_!COUNT!=%%P"
    if !COUNT! LSS 10 (
        echo     %CYAN%[!COUNT!]%RESET%  %%P
    ) else (
        echo    %CYAN%[!COUNT!]%RESET%  %%P
    )
)
set "TOTAL_PACKAGES=!COUNT!"
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo    %YELLOW%[99]%RESET%  !MSG_RENEW_ALL! ^(!TOTAL_PACKAGES!^)
echo     %RED%[0]%RESET%  !MSG_BACK_MAIN!
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo.
set "RENEWAL_SELECTION_CHOICE="
set /p "RENEWAL_SELECTION_CHOICE=  !MSG_ENTER_NUM!: "
if defined RENEWAL_SELECTION_CHOICE set "RENEWAL_SELECTION_CHOICE=!RENEWAL_SELECTION_CHOICE:"=!"
if "!RENEWAL_SELECTION_CHOICE!"=="0" goto MAIN_MENU
if "!RENEWAL_SELECTION_CHOICE!"=="99" (
    set "TARGET_PACKAGES=!CURRENT_PACKAGES!"
    goto RENEWAL_START
)
set "IS_VALID_NUM=0"
for /l %%N in (1,1,!TOTAL_PACKAGES!) do (
    if "!RENEWAL_SELECTION_CHOICE!"=="%%N" set "IS_VALID_NUM=1"
)
if "!IS_VALID_NUM!"=="1" (
    set "TARGET_PACKAGES=!PACKAGE_RENEWAL_%RENEWAL_SELECTION_CHOICE%!"
    goto RENEWAL_START
)
call :PRINT_BAD_INPUT
goto RENEWAL_GROUP_SELECTION

:RENEWAL_START
call :VERIFY_DEVICE_STATE
if errorlevel 1 goto CHECK_DEVICE

set "BATCH_TOTAL=0"
for %%P in (!TARGET_PACKAGES!) do set /a BATCH_TOTAL+=1
echo.
echo   %DARKCYAN%======================================================================%RESET%
echo   %WHITE%!MSG_START_RENEW! ^(!BATCH_TOTAL!^)%RESET%
echo   %DARKCYAN%======================================================================%RESET%

set "IDX=0"
set "CNT_OK=0"
set "CNT_ERR=0"
for %%P in (!TARGET_PACKAGES!) do (
    set /a IDX+=1
    set "ADB_OUT="
    for /f "usebackq delims=" %%R in (`%ADB_BIN% -s !DEVICE_SERIAL! shell pm install-existing --user 0 %%P 2^>^&1`) do (
        set "ADB_OUT=!ADB_OUT! %%R"
    )
    set "DONE_FLAG=0"
    if defined ADB_OUT (
        echo(!ADB_OUT!| findstr /i /c:"installed for user" >nul
        if not errorlevel 1 (
            set /a CNT_OK+=1
            set "DONE_FLAG=1"
            echo   %BADGE_OK% OK %RESET%  [!IDX!/!BATCH_TOTAL!] %%P
        )
    )
    if "!DONE_FLAG!"=="0" (
        set /a CNT_ERR+=1
        echo   %BADGE_ERR% ERR %RESET% [!IDX!/!BATCH_TOTAL!] %%P %GRAY%-!ADB_OUT!%RESET%
    )
)
echo.
echo   %DARKCYAN%----------------------------------------------------------------------%RESET%
echo   !MSG_SUMMARY!: %GREEN%!MSG_CNT_OK!: !CNT_OK!%RESET%  ^|  %RED%!MSG_CNT_ERR!: !CNT_ERR!%RESET%
echo   %DARKCYAN%======================================================================%RESET%
pause
goto MAIN_MENU

rem ================================================================
rem  SUBROUTINES
rem ================================================================
:PRINT_HEADER
echo   %CYAN%    ___    ____   ____     __  ___%RESET%
echo   %CYAN%   /   ^|  / __ \ / __ )   /  ^|/  /___ _____  ____ _____ ____  _____%RESET%
echo   %CYAN%  / /^| ^| / / / // __  ^|  / /^|_/ / __ `/ __ \/ __ `/ __ `/ _ \/ ___/%RESET%
echo   %DARKCYAN% / ___ ^|/ /_/ // /_/ /  / /  / / /_/ / / / / /_/ / /_/ /  __/ /%RESET%
echo   %DARKCYAN%/_/  ^|_/_____//_____/  /_/  /_/\__,_/_/ /_/\__,_/\__, /\___/_/%RESET%
echo     %WHITE%%BOLD%ADB Application Manager%RESET%  %WHITE%v%APP_VERSION%  %AUTHOR%%RESET%      %DARKCYAN%/____/%RESET%
echo   %DARKCYAN%======================================================================%RESET%
exit /b 0

:PRINT_BAD_INPUT
echo.
echo   %BADGE_ERR%  !MSG_BADGE_ERR!  %RESET% %RED%!MSG_INVALID!%RESET%
timeout /t 2 >nul
exit /b 0

:EXEC_UNINSTALL_ONE
set "TARGET_ONE=%~1"
set "CUR_I=%~2"
set "TOT_I=%~3"
set "LAST_OP_OK=0"
set "ADB_OUT="
for /f "usebackq delims=" %%R in (`%ADB_BIN% -s !DEVICE_SERIAL! shell pm uninstall --user 0 !TARGET_ONE! 2^>^&1`) do (
    set "ADB_OUT=!ADB_OUT! %%R"
)
set "DONE_FLAG=0"
if defined ADB_OUT (
    echo(!ADB_OUT!| findstr /i /c:"Success" >nul
    if not errorlevel 1 (
        set /a CNT_OK+=1
        set "DONE_FLAG=1"
        set "LAST_OP_OK=1"
        echo   %BADGE_OK% OK %RESET%   [!CUR_I!/!TOT_I!] !TARGET_ONE!
    )
    if "!DONE_FLAG!"=="0" (
        echo(!ADB_OUT!| findstr /i /c:"not installed" >nul
        if not errorlevel 1 (
            set /a CNT_SKIP+=1
            set "DONE_FLAG=1"
            echo   %GRAY%[SKIP]%RESET% [!CUR_I!/!TOT_I!] !TARGET_ONE! ^(!MSG_NOT_INSTALLED!^)
        )
    )
)
if "!DONE_FLAG!"=="0" (
    set /a CNT_ERR+=1
    echo   %BADGE_ERR% ERR %RESET%  [!CUR_I!/!TOT_I!] !TARGET_ONE! %GRAY%-!ADB_OUT!%RESET%
)
exit /b 0

:VERIFY_DEVICE_STATE
set "DEVICE_STATE="
for /f "delims=" %%S in ('%ADB_BIN% -s !DEVICE_SERIAL! get-state 2^>nul') do set "DEVICE_STATE=%%S"
if "!DEVICE_STATE!"=="device" exit /b 0
echo.
echo   %BADGE_ERR%  !MSG_BADGE_ERR!  %RESET% %RED%!MSG_CONN_LOST! ^(!DEVICE_STATE!^)%RESET%
pause
exit /b 1

:APPLY_LANG
if "!LANG_CODE!"=="RU" goto LANG_RU

:LANG_EN
set "MSG_SCANNING=Scanning for connected Android devices..."
set "MSG_MULTI_TITLE=Multiple devices detected - select target"
set "MSG_WELCOME=Welcome to ADB Application Manager v%APP_VERSION%!"
set "MSG_DEV_BRAND=Manufacturer  "
set "MSG_DEV_MODEL=Device Model  "
set "MSG_DEV_CODE=Codename      "
set "MSG_DEV_ANDR=OS Version    "
set "MSG_DEV_SER=Serial ID     "
set "MSG_DEV_STAT=ADB Status    "
set "MSG_STATUS_OK=Connected"
set "MSG_PRESS_CONTINUE=Press any key to open the Main Menu..."
set "MSG_UNAUTH_TITLE=Device found, waiting for authorization"
set "MSG_UNAUTH_TIP1=1. Unlock your phone and tap 'Allow USB debugging'."
set "MSG_UNAUTH_TIP2=2. Check 'Always allow from this computer'."
set "MSG_OFFLINE_TITLE=Device status is OFFLINE"
set "MSG_OFFLINE_TIP=Reconnect the USB cable or toggle USB Debugging off/on."
set "MSG_BADGE_NODEV=NO DEVICE"
set "MSG_BADGE_ERR=ERROR"
set "MSG_BADGE_WARN=WARNING"
set "MSG_BADGE_INFO=INFO"
set "MSG_NO_DEV_TITLE=No Android device detected"
set "MSG_NO_DEV_TIP1=1. Enable Developer Options and USB Debugging on your phone."
set "MSG_NO_DEV_TIP2=2. Use a data-capable USB cable (not charge-only)."
set "MSG_NO_DEV_TIP3=3. Ensure Android USB / ADB drivers are installed on Windows."
set "MSG_PRESS_SPACE_RETRY=Press SPACE to scan again..."
set "MSG_ACTIVE_DEV=Active device"
set "MSG_MENU_HEADER=Select device OS or category:"
set "MSG_ORIGIN_WARN=If unprotected"
set "MSG_GRP_PREINST=Pre-installed Apps      (Yandex, RuStore, Social, etc.)"
set "MSG_GRP_SPYWARE=Spyware & Adware        (OEM backdoors, ad-installers)"
set "MSG_GRP_CUSTOM_PRESET=Custom Builder Preset"
set "MSG_MENU_SEARCH=Search & uninstall packages on phone"
set "MSG_MENU_CUSTOM=Uninstall by exact package name"
set "MSG_MENU_RENEW=App Renewal (Restore uninstalled apps)"
set "MSG_EXIT=Exit"
set "MSG_ENTER_NUM=Enter number"
set "MSG_INVALID=Invalid input. Please try again."
set "MSG_SEARCH_TITLE=Search Installed Packages on Device"
set "MSG_SEARCH_HINT=Enter keyword (e.g. xiaomi, vivo, yandex, facebook):"
set "MSG_SEARCH_PROMPT=Keyword"
set "MSG_SEARCHING=Searching packages on device..."
set "MSG_SEARCH_NONE=No matching packages found on device."
set "MSG_SEARCH_RESULTS=Matches for"
set "MSG_TOTAL_FOUND=Found"
set "MSG_SEARCH_ACT_INTERACT=Interact with list (delete by number)"
set "MSG_SEARCH_INTERACT_TITLE=Pick package number to uninstall"
set "MSG_TAG_REMOVED=REMOVED"
set "MSG_CUSTOM_TITLE=Custom Package Uninstall (User 0)"
set "MSG_CUSTOM_HINT=Enter full package ID (e.g. com.example.app):"
set "MSG_CUSTOM_WARN=Double-check the package name before removing!"
set "MSG_PKG_NAME=Package name"
set "MSG_SELECTED_PKG=Selected package"
set "MSG_CONFIRM_YES=Type Y to confirm, or any key to cancel"
set "MSG_CANCELLED=Operation cancelled."
set "MSG_GROUP_LABEL=Category"
set "MSG_EMPTY_GROUP=This category has no packages configured."
set "MSG_SELECT_UNINSTALL=Select package number to uninstall (User 0)"
set "MSG_UNINSTALL_ALL=Uninstall ALL in this category"
set "MSG_BACK_MAIN=Back to Main Menu"
set "MSG_CONFIRM_ALL_WARN=Uninstall ALL packages in this category?"
set "MSG_CONFIRM_YN=Confirm [Y/N]"
set "MSG_START_UNINSTALL=Starting UNINSTALL for User 0"
set "MSG_NOT_INSTALLED=not installed"
set "MSG_SUMMARY=Summary"
set "MSG_CNT_OK=Succeeded"
set "MSG_CNT_SKIP=Skipped"
set "MSG_CNT_ERR=Errors"
set "MSG_RENEW_TITLE=App Renewal - Restore for User 0"
set "MSG_RENEW_SUB=Select a category or view all uninstalled packages"
set "MSG_RENEW_ALL_DELETED=View ALL uninstalled packages & restore"
set "MSG_RENEW_CUSTOM=Restore manually by package name"
set "MSG_SCAN_DELETED=Scanning uninstalled packages for User 0..."
set "MSG_DELETED_TITLE=Uninstalled system packages available to restore"
set "MSG_NO_DELETED=No uninstalled packages found for User 0."
set "MSG_MULTI_PICK_HINT=Tip: enter one number (e.g. 3) or several (e.g. 1 3 5)"
set "MSG_RENEW_GRP=Renewal Category"
set "MSG_SELECT_RENEW=Select package number to restore (User 0)"
set "MSG_RENEW_ALL=Restore ALL"
set "MSG_BACK_RENEW=Back to Renewal Menu"
set "MSG_START_RENEW=Starting RENEWAL for User 0"
set "MSG_CONN_LOST=Connection lost or device busy"
set "MSG_GOODBYE=Exiting ADB Application Manager v%APP_VERSION%. Goodbye!"
exit /b 0

:LANG_RU
set "MSG_SCANNING=Поиск подключенных Android-устройств..."
set "MSG_MULTI_TITLE=Найдено несколько устройств - выберите нужное"
set "MSG_WELCOME=Добро пожаловать в ADB Application Manager v%APP_VERSION%!"
set "MSG_DEV_BRAND=Производитель "
set "MSG_DEV_MODEL=Модель        "
set "MSG_DEV_CODE=Кодовое имя   "
set "MSG_DEV_ANDR=Версия ОС     "
set "MSG_DEV_SER=Серийный ID   "
set "MSG_DEV_STAT=Статус ADB    "
set "MSG_STATUS_OK=Подключено"
set "MSG_PRESS_CONTINUE=Нажмите любую клавишу для перехода в главное меню..."
set "MSG_UNAUTH_TITLE=Устройство найдено, но НЕ АВТОРИЗОВАНО"
set "MSG_UNAUTH_TIP1=1. Разблокируйте экран телефона и нажмите 'Разрешить отладку по USB'."
set "MSG_UNAUTH_TIP2=2. Поставьте галочку 'Всегда разрешать для этого компьютера'."
set "MSG_OFFLINE_TITLE=Устройство в статусе OFFLINE"
set "MSG_OFFLINE_TIP=Переподключите USB-кабель или выключите/включите отладку по USB."
set "MSG_BADGE_NODEV=НЕТ СВЯЗИ"
set "MSG_BADGE_ERR=ОШИБКА"
set "MSG_BADGE_WARN=ВНИМАНИЕ"
set "MSG_BADGE_INFO=ИНФО"
set "MSG_NO_DEV_TITLE=Android-устройство не обнаружено"
set "MSG_NO_DEV_TIP1=1. Включите 'Для разработчиков' и 'Отладка по USB' на телефоне."
set "MSG_NO_DEV_TIP2=2. Используйте кабель с передачей данных (не только зарядка)."
set "MSG_NO_DEV_TIP3=3. Проверьте, установлены ли драйверы Android USB / ADB в Windows."
set "MSG_PRESS_SPACE_RETRY=Нажмите ПРОБЕЛ для повторного поиска..."
set "MSG_ACTIVE_DEV=Активное устройство"
set "MSG_MENU_HEADER=Выберите категорию оболочки или приложений:"
set "MSG_ORIGIN_WARN=Если нет защиты"
set "MSG_GRP_PREINST=Предустановленное ПО    (Яндекс, RuStore, ВК, Госуслуги)"
set "MSG_GRP_SPYWARE=Вредоносное ПО и слежка (FOTA-бэкдоры, реклама, трекеры)"
set "MSG_GRP_CUSTOM_PRESET=Свой список из Script Builder"
set "MSG_MENU_SEARCH=Поиск и удаление пакетов на телефоне"
set "MSG_MENU_CUSTOM=Удаление по имени пакета"
set "MSG_MENU_RENEW=Восстановление удаленных приложений"
set "MSG_EXIT=Выход"
set "MSG_ENTER_NUM=Введите номер"
set "MSG_INVALID=Неверный ввод. Попробуйте еще раз."
set "MSG_SEARCH_TITLE=Поиск пакетов на устройстве"
set "MSG_SEARCH_HINT=Введите ключевое слово (например: xiaomi, vivo, yandex, facebook):"
set "MSG_SEARCH_PROMPT=Ключевое слово"
set "MSG_SEARCHING=Поиск пакетов на устройстве..."
set "MSG_SEARCH_NONE=Подходящие пакеты на устройстве не найдены."
set "MSG_SEARCH_RESULTS=Найдено по запросу"
set "MSG_TOTAL_FOUND=Всего"
set "MSG_SEARCH_ACT_INTERACT=Взаимодействовать со списком (удалять по номеру)"
set "MSG_SEARCH_INTERACT_TITLE=Выберите номер пакета для удаления"
set "MSG_TAG_REMOVED=УДАЛЕН"
set "MSG_CUSTOM_TITLE=Удаление по точному имени пакета (User 0)"
set "MSG_CUSTOM_HINT=Введите полное имя пакета (например: com.example.app):"
set "MSG_CUSTOM_WARN=Убедитесь в точности имени пакета перед удалением!"
set "MSG_PKG_NAME=Имя пакета"
set "MSG_SELECTED_PKG=Выбранный пакет"
set "MSG_CONFIRM_YES=Введите Y для удаления или любую клавишу для отмены"
set "MSG_CANCELLED=Операция отменена."
set "MSG_GROUP_LABEL=Категория"
set "MSG_EMPTY_GROUP=В этой категории не выбрано ни одного пакета."
set "MSG_SELECT_UNINSTALL=Выберите номер пакета для удаления (User 0)"
set "MSG_UNINSTALL_ALL=Удалить ВСЕ в этой категории"
set "MSG_BACK_MAIN=Назад в главное меню"
set "MSG_CONFIRM_ALL_WARN=Вы уверены, что хотите удалить ВСЕ пакеты в этой категории?"
set "MSG_CONFIRM_YN=Подтвердить [Y/N]"
set "MSG_START_UNINSTALL=Запуск УДАЛЕНИЯ для User 0"
set "MSG_NOT_INSTALLED=не установлен"
set "MSG_SUMMARY=Итог"
set "MSG_CNT_OK=Успешно"
set "MSG_CNT_SKIP=Пропущено"
set "MSG_CNT_ERR=Ошибок"
set "MSG_RENEW_TITLE=Восстановление удаленных приложений (User 0)"
set "MSG_RENEW_SUB=Выберите категорию или просмотрите все удаленные на телефоне"
set "MSG_RENEW_ALL_DELETED=Посмотреть ВСЕ удаленные приложения и восстановить"
set "MSG_RENEW_CUSTOM=Восстановить вручную по имени пакета"
set "MSG_SCAN_DELETED=Поиск всех удаленных приложений для User 0..."
set "MSG_DELETED_TITLE=Удаленные приложения, доступные для восстановления"
set "MSG_NO_DELETED=Удаленных системных приложений для User 0 не найдено."
set "MSG_MULTI_PICK_HINT=Подсказка: введите одну цифру (3) или несколько через пробел (1 3 5)"
set "MSG_RENEW_GRP=Категория восстановления"
set "MSG_SELECT_RENEW=Выберите номер пакета для восстановления (User 0)"
set "MSG_RENEW_ALL=Восстановить ВСЕ"
set "MSG_BACK_RENEW=Назад в меню восстановления"
set "MSG_START_RENEW=Запуск ВОССТАНОВЛЕНИЯ для User 0"
set "MSG_CONN_LOST=Связь с устройством потеряна"
set "MSG_GOODBYE=Выход из ADB Application Manager v%APP_VERSION%. До встречи!"
exit /b 0

:END
echo.
echo   !MSG_GOODBYE!
popd
endlocal
exit /b 0

:END_FAIL
popd
endlocal
exit /b 2