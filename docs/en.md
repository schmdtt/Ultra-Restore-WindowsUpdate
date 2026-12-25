![Ultra Restore · Windows Update](banner.png)

[Русский](../README.md) · **English**

A batch script for Windows 10 and 11 when a system tweak hides the Windows Update page or disables update services.

[Read the batch file](../Ultra-Restore-WindowsUpdate.bat) · [MIT license](../LICENSE)

## Before you run it

The script requires administrator privileges. It removes Windows Update policy keys and resets Settings page visibility restrictions. On a managed computer, contact your administrator first.

The script attempts to export four registry keys to `%USERPROFILE%\Desktop\WU_Restore_Backup`. These exports do not cover services, files or scheduled tasks. Back up important data separately. Running the script again can overwrite earlier registry exports and remove previous cache folders ending in `.old`.

## Run and verify

1. Review the batch file above and select **Download raw file**.
2. Run the file and approve the Windows prompt. Close the console to cancel before changes begin, or press **Enter** to proceed.
3. When the script finishes, save your work and restart the computer. Open Windows Update and select **Check for updates**.

## What changes

The script reconfigures services and their recovery settings, looks for missing files in the local WinSxS store, renames the `SoftwareDistribution` and `catroot2` caches, enables update tasks and registers the Settings app again.

The script prints `SUCCESS` even if individual commands fail. Check the result in Windows Update. If the required components are missing from WinSxS, the script cannot restore them from the local store.
