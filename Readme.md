```text
      ___    ____   ____     __  ___
     /   |  / __ \ / __ )   /  |/  /___ _____  ____ _____ ____  _____
    / /| | / / / // __  |  / /|_/ / __ `/ __ \/ __ `/ __ `/ _ \/ ___/
   / ___ |/ /_/ // /_/ /  / /  / / /_/ / / / / /_/ / /_/ /  __/ /
  /_/  |_/_____//_____/  /_/  /_/\__,_/_/ /_/\__,_/\__, /\___/_/
                                                  /____/
```

**ADB Application Manager v2.0** — by **TheZenitiK**

![Version](https://img.shields.io/badge/version-2.0-111827?style=flat-square)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux-111827?style=flat-square)
![Root](https://img.shields.io/badge/root-not%20required-111827?style=flat-square)

---

Console utility (`.bat` for Windows and `.sh` for Linux) for safely removing pre-installed bloatware, adware, and spyware on Android without root access.

### Features

- **Official Android SDK Platform-Tools** — works directly through Google's official `adb` binary with no third-party wrappers.
- **Windows & Linux** — full feature parity between `ADB Application Manager v2.0.bat` (UTF-8 `chcp 65001`, Admin-safe) and `ADB_Application_Manager_v2.0.sh` (Bash with auto `chmod +x ./adb`).
- **Bilingual UI (EN / RU)** — language selection on launch.
- **Smart Device Detection** — handles `device`, `unauthorized`, and `offline` states, multi-device selection, and displays an aligned device info card.
- **7 Curated Categories** — `MIUI / HyperOS`, `OriginOS`, `ColorOS`, `RealmeUI`, `Google Apps`, `Pre-installed Apps`, and `Pre-installed Spyware & Adware`.
- **Interactive Search & Uninstall (`[40]`)** — search installed packages by keyword and remove selected items by number in a single loop.
- **Custom Package Removal (`[50]`)** — remove any exact package ID for `User 0` with confirmation.
- **Restore & Deleted Scanner (`[88]`)** — restore apps by category, by package name, or use `[9]` to list all uninstalled `User 0` packages and restore selected ones (`1 3 5`) or all at once (`99`).

### Preview

<p align="center">
  <img src="https://github.com/user-attachments/assets/61038b7e-6bef-4fdc-b4ce-5b34480d12c9" alt="ADB Application Manager v2.0" width="822" />
</p>

### Setup & Run

1. On your Android device, open **Settings -> About Phone**, tap **Build Number** 7 times, then enable **USB Debugging** in **Developer Options**.
2. Download the official **[Android SDK Platform-Tools](https://developer.android.com/tools/releases/platform-tools)** from Google.
3. Place the required files in one folder and launch:

**Windows:**
```text
ADB-Application-Manager/
├── ADB Application Manager v2.0.bat
├── adb.exe
├── AdbWinApi.dll
└── AdbWinUsbApi.dll
```

**Linux:**
```bash
chmod +x ADB_Application_Manager_v2.0.sh
./ADB_Application_Manager_v2.0.sh
```
*(Place the Linux `adb` binary next to `ADB_Application_Manager_v2.0.sh`.)*

> Packages are removed via `pm uninstall --user 0` without modifying the system partition and can be restored anytime via `[88]`.

---

<details>
<summary><strong>Русский</strong> (нажмите, чтобы развернуть)</summary>

Консольная утилита (`.bat` для Windows и `.sh` для Linux) для безопасного удаления предустановленного ПО, рекламы и шпионских модулей на Android без Root-прав.

### Возможности

- **Официальный Android SDK Platform-Tools** — использует оригинальный `adb` напрямую от Google без сторонних оболочек и скрытых служб.
- **Windows и Linux** — полный паритет функций между `ADB Application Manager v2.0.bat` (кодировка UTF-8 `chcp 65001`, запуск от администратора) и `ADB_Application_Manager_v2.0.sh` (Bash, автовыдача прав `chmod +x ./adb`).
- **Два языка (RU / EN)** — выбор русского или английского языка при запуске.
- **Надежное определение устройства** — распознает статусы `device`, `unauthorized` и `offline`, поддерживает несколько устройств и выводит ровную карточку характеристик.
- **7 готовых категорий** — `MIUI / HyperOS`, `OriginOS`, `ColorOS`, `RealmeUI`, `Google Apps`, `Предустановленное ПО` и `Вредоносное ПО и слежка`.
- **Интерактивный поиск и удаление (`[40]`)** — поиск пакетов на телефоне по ключевому слову и удаление прямо из списка по номеру.
- **Удаление по имени пакета (`[50]`)** — точечное удаление любого пакета для `User 0` с подтверждением.
- **Восстановление и просмотр удаленных (`[88]`)** — возврат приложений по категориям, по имени пакета или через пункт `[9]` для просмотра всех удаленных пакетов и восстановления выбранных (`1 3 5`) либо всех сразу (`99`).

### Установка и запуск

1. На смартфоне откройте **Настройки -> О телефоне**, нажмите **7 раз на Номер сборки**, затем включите **Отладка по USB** в разделе **Для разработчиков**.
2. Скачайте официальный **[Android SDK Platform-Tools](https://developer.android.com/tools/releases/platform-tools)** с сайта Google.
3. Положите нужные файлы в одну папку и запустите скрипт:

**Windows:**
```text
ADB-Application-Manager/
├── ADB Application Manager v2.0.bat
├── adb.exe
├── AdbWinApi.dll
└── AdbWinUsbApi.dll
```

**Linux:**
```bash
chmod +x ADB_Application_Manager_v2.0.sh
./ADB_Application_Manager_v2.0.sh
```
*(Положите файл `adb` из Linux-архива Platform-Tools рядом со скриптом.)*

> Удаление выполняется командой `pm uninstall --user 0` — системный раздел не затрагивается, любое приложение можно вернуть через пункт `[88]`.

</details>
