# CS2-UTILITY

A Windows 10 and 11 batch utility for maintaining Counter-Strike 2, Steam, and Windows. Use it to find your CS2 installation, set up an autoexec, change launch options, clear shader caches, or reset CS2 Steam Cloud data.

## Download and run

Download [cs2utility.bat](https://github.com/er1nz/CS2-UTILITY/releases/download/v0.0.5/cs2utility.bat) from the v0.0.5 release and open it. Run it as administrator if you plan to use **Device Manager** or **System Cleanup**. **Corruption Checker** requests administrator access when needed.

## What's new in v0.0.5

- The main menu groups CS2 and Steam tools, Windows maintenance, and hardware tools.
- **USB Port Check** shows which hubs and controllers your mouse and keyboard are connected through. Move a device to another port and scan again to compare paths.
- **Device Manager** adds a hardware scan and options for USB, PCIe, network adapter power saving, and system timers. Start with **Scan** to see what the tool finds. The restore option uses the settings saved by the tool.
- **Cache Cleaning** combines DirectX, NVIDIA, and CS2 shader cleanup. If you remove compiled CS2 shaders, verify the game files in Steam when prompted.
- **Corruption Checker** scans fixed NTFS drives with CHKDSK and runs Windows repairs with DISM and SFC. It reports exit codes and leaves any restart to you.
- **System Cleanup** clears Windows and app caches. It also closes Steam, empties Downloads and the Recycle Bin, removes Windows.old and shadow copies, and disables hibernation. Back up files you want to keep before confirming.

## Links and credits

- Built by [er1nz](https://github.com/er1nz). [Telegram](https://t.me/qqer1nz) | [Profile](https://guns.lol/er1nz)
- Earlier Network Tweaker by [Ancel](https://github.com/ancel1x/Ancels-Performance-Batch).
- Earlier Corruption Checker by [Falcon Tweaks](https://discord.gg/7hAUNJNPK7).
- Inspired by [Fortnite Utility](https://github.com/arsenzaaa/FORTNITE-UTILITY) by [arsenza](https://github.com/arsenzaaa).

![CS2 Utility logo](CS2.png)
