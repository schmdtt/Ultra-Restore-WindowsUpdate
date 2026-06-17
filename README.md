<div align="center">
<a name="english"></a>

# 🛠️ Windows Update — Ultra Restore Tool

**One-click repair for a missing, broken, or disabled Windows Update on Windows 10 & 11.**

![Platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%2011-0078D6?logo=windows&logoColor=white)
![Script](https://img.shields.io/badge/script-Batch%20(.bat)-4D4D4D?logo=windowsterminal&logoColor=white)
![No dependencies](https://img.shields.io/badge/dependencies-none-success)
![License](https://img.shields.io/badge/license-MIT-green)
![Version](https://img.shields.io/badge/version-1.0-blue)

**English** · [Русский](#russian)

</div>

---

## 📖 Overview

After aggressive "debloat" / privacy tweaks, the **Windows Update** page often disappears from Settings, gets disabled, or shows **"Something went wrong. Try to reopen Settings later."**

**Ultra Restore Tool** is a single `.bat` file that reverses those tweaks and rebuilds Windows Update to its working defaults — **no Python, no DISM/SFC, no external utilities**. Just download, double-click, press Enter.

## ✨ Features

- 🔓 **Un-hides the Update page** — removes `SettingsPageVisibility`, `NoWindowsUpdate` and the whole `WindowsUpdate` policy branch.
- ⚙️ **Resets services to true Windows defaults** — `wuauserv`, `BITS`, `UsoSvc`, `DoSvc`, `CryptSvc`, `TrustedInstaller`, `WaaSMedicSvc` (correct startup types, not just "Automatic"), and unlocks the service permissions some blockers set.
- ♻️ **Service auto-recovery** — restart-on-failure for the core update services.
- 🧩 **Restores deleted/renamed files** — brings back `MoUsoCoreWorker.exe`, `usosvcimpl.dll`, `UIEOrchestrator.exe`, `WaaSMedicSvcImpl.dll` and renamed `*_BAK.dll` files **from your own WinSxS component store** (no download needed).
- 🧹 **Resets the update cache** — `SoftwareDistribution` & `catroot2`, plus re-registers update DLLs.
- ⏰ **Re-enables scheduled tasks** — `UpdateOrchestrator`, `WaaSMedic`, `WindowsUpdate`, `InstallService`.
- 🪟 **Re-registers the Settings app.**
- 💾 **Backs up** every changed registry key to your Desktop first.
- 🖱️ **Zero friction** — auto-elevates (UAC), one Enter to run, no questions in the middle.

## 🚀 Usage

1. Download **`Ultra-Restore-WindowsUpdate.bat`**.
2. **Double-click** it → click **Yes** on the UAC prompt (it elevates itself).
3. Press **ENTER** to start.
4. When it finishes, **restart your PC**.

> Tip: you can also right-click → **Run as administrator**.

## 🖥️ What it looks like

```text
============================================================
         WINDOWS UPDATE  --  ULTRA RESTORE TOOL
                    for Windows 10 / 11   v1.0
                 by schmdtt   github.com/schmdtt
============================================================
 [1/9] Backing up affected registry keys...
 [2/9] Removing policies that hide or block Windows Update...
 [3/9] Restoring Windows Update services to defaults...
 [4/9] Setting service auto-recovery...
 [5/9] Restoring renamed or deleted Windows Update files...
 [6/9] Resetting Windows Update components...
 [7/9] Re-enabling Windows Update scheduled tasks...
 [8/9] Re-registering the Settings app...
 [9/9] Refreshing group policy...
============================================================
   SUCCESS  --  Windows Update components were restored.
   [*] Please RESTART your PC now to complete the repair.
============================================================
```

## 🔒 Safety

- A backup of all changed registry keys is saved to `Desktop\WU_Restore_Backup` **before** anything is modified.
- The update cache is **renamed** (`.old` suffix), not deleted — Windows rebuilds it automatically.
- Restored files are copied from **your own** Windows component store (`WinSxS`) — nothing is downloaded.
- **Your personal files are never touched.**

## ⚠️ When this will NOT be enough

This tool fixes the common cases (services disabled, page hidden, a few files removed). It **cannot** fully rebuild a system that was *deeply* gutted — for example by **Win 10 Tweaker**'s "remove updates" feature on Windows 11, which strips many components and registrations. If Update still shows *"Something went wrong"* after a reboot, use one of these:

1. **The tweaker's own rollback** — reinstall the tool you used and run its "undo / rollback all tweaks".
2. **In-place upgrade repair** — run `setup.exe` from a Windows 11 ISO and choose **"Keep personal files and apps"**. This reinstalls all system files and registrations **without losing your data**.

## 📋 Requirements

- Windows 10 or 11
- Administrator rights (the script requests them automatically)
- Windows PowerShell (built into Windows — used internally)

## 📜 Disclaimer

Provided **as-is** under the MIT License. System repair always carries some risk — if you are unsure, test in a virtual machine first. The author is not responsible for any damage.

---

<div align="center">
<a name="russian"></a>

# 🇷🇺 Русский

[English](#english) · **Русский**

</div>

## 📖 Описание

После агрессивных «твиков» и деблоатеров страница **Центра обновления Windows** часто пропадает из «Параметров», отключается или показывает ошибку **«Что-то пошло не так. Попытайтесь повторно открыть параметры позже.»**

**Ultra Restore Tool** — это один `.bat`-файл, который откатывает такие изменения и восстанавливает Центр обновления к рабочему состоянию — **без Python, без DISM/SFC, без сторонних утилит**. Просто скачай, дважды кликни, нажми Enter.

## ✨ Возможности

- 🔓 **Возвращает страницу обновлений** — удаляет `SettingsPageVisibility`, `NoWindowsUpdate` и всю ветку политик `WindowsUpdate`.
- ⚙️ **Сбрасывает службы к родным значениям Windows** — `wuauserv`, `BITS`, `UsoSvc`, `DoSvc`, `CryptSvc`, `TrustedInstaller`, `WaaSMedicSvc` (правильные типы запуска, а не просто «Авто»), и снимает блокировку прав, которую ставят блокировщики.
- ♻️ **Авто-восстановление служб** — перезапуск при сбое для ключевых служб обновления.
- 🧩 **Восстанавливает удалённые/переименованные файлы** — возвращает `MoUsoCoreWorker.exe`, `usosvcimpl.dll`, `UIEOrchestrator.exe`, `WaaSMedicSvcImpl.dll` и переименованные `*_BAK.dll` **из твоего же хранилища компонентов WinSxS** (без скачивания).
- 🧹 **Сбрасывает кэш обновлений** — `SoftwareDistribution` и `catroot2`, перерегистрирует DLL обновления.
- ⏰ **Включает запланированные задачи** — `UpdateOrchestrator`, `WaaSMedic`, `WindowsUpdate`, `InstallService`.
- 🪟 **Перерегистрирует приложение «Параметры».**
- 💾 **Делает резервную копию** всех изменяемых ключей реестра на Рабочий стол.
- 🖱️ **Максимально просто** — сам запрашивает права (UAC), один Enter для старта, без вопросов посередине.

## 🚀 Как пользоваться

1. Скачай **`Ultra-Restore-WindowsUpdate.bat`**.
2. **Дважды кликни** по нему → нажми **«Да»** в окне UAC (права запрашиваются автоматически).
3. Нажми **ENTER** для старта.
4. По завершении **перезагрузи ПК**.

> Совет: можно также правый клик → **«Запуск от имени администратора»**.

## 🔒 Безопасность

- Резервная копия всех изменяемых ключей реестра сохраняется в `Рабочий стол\WU_Restore_Backup` **до** любых изменений.
- Кэш обновлений **переименовывается** (суффикс `.old`), а не удаляется — Windows пересоздаёт его сам.
- Восстанавливаемые файлы берутся из **твоего же** хранилища компонентов (`WinSxS`) — ничего не качается из интернета.
- **Личные файлы не затрагиваются.**

## ⚠️ Когда этого будет НЕДОСТАТОЧНО

Инструмент чинит типовые случаи (службы отключены, страница скрыта, удалено несколько файлов). Он **не** способен полностью восстановить систему, выпотрошенную *глубоко* — например функцией «удаления обновлений» в **Win 10 Tweaker** на Windows 11, которая вырезает множество компонентов и регистраций. Если после перезагрузки обновления всё ещё показывают *«Что-то пошло не так»* — используй один из вариантов:

1. **Откат самим твикером** — переустанови инструмент, которым ломал, и выполни «откатить все твики».
2. **Восстановительная переустановка (In-place)** — запусти `setup.exe` с ISO Windows 11 и выбери **«Сохранить личные файлы и приложения»**. Переустанавливает все системные файлы и регистрации **без потери данных**.

## 📋 Требования

- Windows 10 или 11
- Права администратора (запрашиваются автоматически)
- Windows PowerShell (встроен в Windows — используется внутри)

## 📜 Отказ от ответственности

Предоставляется **«как есть»** по лицензии MIT. Ремонт системы всегда несёт некоторый риск — если не уверен, сначала протестируй в виртуальной машине. Автор не несёт ответственности за возможный ущерб.

---

<div align="center">

Made with care by **[schmdtt](https://github.com/schmdtt)** · MIT License

</div>
