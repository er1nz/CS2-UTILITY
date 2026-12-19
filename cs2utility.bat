@echo off
setlocal EnableDelayedExpansion
set "CORRUPTION_ELEVATED="
if /i "%~1"=="--admin-corruption-checker" set "CORRUPTION_ELEVATED=1"

:: Set console colors and title
title CS2 Utility Tool
color 0B

:: Initialize variables
set "SCRIPT_VERSION=0.0.5"
set "TEMP_DIR=%TEMP%\CS2Utility"
set "CS2_DETECTED_PATH="
set "CS2_CFG_PATH="
set "CS2_BIN_PATH="

:: Create temporary directory if it doesn't exist
if not exist "%TEMP_DIR%" mkdir "%TEMP_DIR%" >nul 2>&1

if defined CORRUPTION_ELEVATED goto :runCorruptionChecker
mode con: cols=96 lines=34 >nul 2>&1
cls
echo.
echo  ================================================================================
echo                         CS2 UTILITY  //  STARTING
echo.
powershell -NoLogo -NoProfile -Command "$s=@('|','/','-','\'); for($i=0;$i -lt 20;$i++){$n=($i+1)*4; [Console]::Write(([char]13)+'  Loading '+$s[[int]($i/5)]+'  '+('#'*$n)+('.'*(80-$n))); Start-Sleep -Milliseconds 35}; [Console]::WriteLine()"

:mainMenu
cls
echo.
echo  +==============================================================================================+
echo  ^|                         CS2 UTILITY  //  CONTROL PANEL                                     ^|
echo  ^|                         Counter-Strike 2 maintenance  -  v%SCRIPT_VERSION%                    ^|
echo  +==============================================================================================+
echo.
echo    CS2 ^& STEAM TOOLS
echo    [1]  CACHE CLEANING       Shader, NVIDIA and CS2 caches
echo    [2]  AUTOEXEC             Create or update autoexec.cfg
echo    [3]  LAUNCH OPTIONS       Configure CS2 launch parameters
echo    [4]  STEAM TWEAKS         Performance and convenience tools
echo    [5]  CS2 INSTALL SCAN     Find and verify the game installation
echo    [6]  STEAM CLOUD RESET    Deep clean CS2 cloud data
echo.
echo    WINDOWS MAINTENANCE
echo    [7]  CORRUPTION CHECKER   Check and repair Windows files
echo    [8]  SYSTEM CLEANUP       Clean Windows and application caches
echo.
echo    USB ^& HARDWARE
echo    [9]  DEVICE MANAGER       USB, PCIe and power tuning
echo    [10] USB PORT CHECK       Detect mouse and keyboard controller path
echo.
echo    [11] EXIT
echo  +==============================================================================================+
echo    Select 1-11  ^|  Press a number to continue
set "choice="
set /p "choice=  ^> "

:: Input validation
if not defined choice (
    :: Check if we're in a loop (prevent infinite loops in non-interactive mode)
    if not defined MENU_RETRY_COUNT set MENU_RETRY_COUNT=0
    set /a MENU_RETRY_COUNT+=1
    if !MENU_RETRY_COUNT! GEQ 3 (
        echo.
        echo [ERROR] Unable to read input. Script may be running in non-interactive mode.
        echo Please run this script by double-clicking it or from cmd.exe
        echo.
        pause
        goto :exitScript
    )
    call :showError "No option selected. Please try again."
    goto :mainMenu
)

:: Reset retry counter on successful input
set MENU_RETRY_COUNT=0

:: Remove any spaces and validate input
set "choice=%choice: =%"
if "%choice%"=="1" goto :cacheCleaning
if "%choice%"=="2" goto :addAutoexec
if "%choice%"=="3" goto :LaunchSettings
if "%choice%"=="4" goto :applySteamTweaks 
if "%choice%"=="5" goto :testCS2Detection
if "%choice%"=="6" goto :deepCleanSteamCloud
if "%choice%"=="7" goto :runCorruptionChecker
if "%choice%"=="8" goto :systemCleanup
if "%choice%"=="9" goto :deviceManager
if "%choice%"=="10" goto :usbPortCheck
if "%choice%"=="11" goto :exitScript

call :showError "Invalid choice '%choice%'. Please select a number between 1-11."
goto :mainMenu

:: ============================================================================
:usbPortCheck
cls
set "CS2UTILITY_SOURCE=%~f0"
set "USB_SCAN_TEMP=%TEMP_DIR%\UsbPortScan-%RANDOM%-%RANDOM%.ps1"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$lines = [IO.File]::ReadAllLines($env:CS2UTILITY_SOURCE, [Text.Encoding]::UTF8); $scriptLines = @($lines | Where-Object { $_.StartsWith('::USBSCAN:') } | ForEach-Object { $_.Substring(10) }); if ($scriptLines.Count -eq 0) { exit 2 }; [IO.File]::WriteAllText($env:USB_SCAN_TEMP, ($scriptLines -join [Environment]::NewLine), [Text.Encoding]::UTF8)"
if errorlevel 1 (
    del /f /q "%USB_SCAN_TEMP%" >nul 2>&1
    echo [ERROR] Could not extract the embedded USB scan script.
    pause
    goto :mainMenu
)
mode con: cols=96 lines=120 >nul 2>&1
echo Starting USB port topology scan...
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%USB_SCAN_TEMP%"
if errorlevel 1 (
    echo [ERROR] USB port scan exited with an error.
    pause
)
del /f /q "%USB_SCAN_TEMP%" >nul 2>&1
mode con: cols=96 lines=34 >nul 2>&1
goto :mainMenu

:: ============================================================================
:deviceManager
cls
fltmc >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Administrator privileges are required for Device Manager tuning.
    echo Close this window, right-click cs2utility.bat, and select "Run as administrator".
    pause
    goto :mainMenu
)
set "CS2UTILITY_SOURCE=%~f0"
set "DEVICE_MANAGER_TEMP=%TEMP_DIR%\DeviceManager-%RANDOM%-%RANDOM%.ps1"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$lines = [IO.File]::ReadAllLines($env:CS2UTILITY_SOURCE, [Text.Encoding]::UTF8); $scriptLines = @($lines | Where-Object { $_.StartsWith('::DMPS1:') } | ForEach-Object { $_.Substring(8) }); if ($scriptLines.Count -eq 0) { exit 2 }; [IO.File]::WriteAllText($env:DEVICE_MANAGER_TEMP, ($scriptLines -join [Environment]::NewLine), [Text.Encoding]::UTF8)"
if errorlevel 1 (
    del /f /q "%DEVICE_MANAGER_TEMP%" >nul 2>&1
    echo [ERROR] Could not extract the embedded Device Manager script.
    pause
    goto :mainMenu
)
echo Starting Device Manager tuning...
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%DEVICE_MANAGER_TEMP%"
if errorlevel 1 (
    echo [ERROR] Device Manager tuning exited with an error.
    pause
)
del /f /q "%DEVICE_MANAGER_TEMP%" >nul 2>&1
goto :mainMenu
:: SYSTEM CLEANUP
:: ============================================================================
:systemCleanup
cls
fltmc >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Administrator privileges are required for system cleanup.
    echo Close this window, right-click cs2utility.bat, and select "Run as administrator".
    pause
    goto :mainMenu
)
echo ===============================================================================
echo                            SYSTEM CLEANUP
echo ===============================================================================
echo.
echo This removes files from Downloads, the Recycle Bin, Windows and app caches.
echo It also disables hibernation and removes Windows.old and restore point shadows.
echo Steam will be closed. These actions cannot be undone.
echo.
choice /c 12 /n /m "Press 1 to continue or 2 to cancel: "
if errorlevel 2 goto :mainMenu
goto :runSystemCleanup

:runSystemCleanup
cls
echo Cleaning system and application caches...
set "DL=%USERPROFILE%\Downloads"
del /f /s /q "%DL%\*" >nul 2>&1
for /d %%D in ("%DL%\*") do rd /s /q "%%~fD" >nul 2>&1
powershell -NoProfile -ExecutionPolicy Bypass -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1
start "" "%WINDIR%\System32\wsreset.exe" >nul 2>&1
powercfg -h off >nul 2>&1
taskkill /f /im steam.exe >nul 2>&1
taskkill /f /im steamservice.exe >nul 2>&1
taskkill /f /im steamwebhelper.exe >nul 2>&1
call :ClearContents "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache\Cache_Data"
call :ClearContents "%LOCALAPPDATA%\NVIDIA\DXCache"
call :ClearContents "%LOCALAPPDATA%\AMD\DXCache"
call :ClearContents "%LOCALAPPDATA%\AMD\GLCache"
call :ClearContents "%ProgramData%\Microsoft\Windows\WER"
call :ClearContents "%WINDIR%\Minidump"
call :ClearContents "%WINDIR%\LiveKernelReports"
call :ClearContents "%WINDIR%\CrashDumps"
call :ClearContents "%WINDIR%\Logs"
call :ClearContents "%WINDIR%\Prefetch"
call :ClearContents "%WINDIR%\Temp"
call :ClearContents "%LOCALAPPDATA%\Temp"
call :ClearContents "%LOCALAPPDATA%\Steam\htmlcache"
call :ClearContents "%ProgramFiles(x86)%\Steam\steamapps\shadercache"
sc stop wuauserv >nul 2>&1
for /l %%I in (1,1,30) do (
    sc query wuauserv | findstr /i "STOPPED" >nul 2>&1 && goto :cleanupWuaStopped
    timeout /t 1 /nobreak >nul
)
:cleanupWuaStopped
call :ClearContents "%WINDIR%\SoftwareDistribution\Download"
takeown /f "%SystemDrive%\Windows.old" /r /d y >nul 2>&1
icacls "%SystemDrive%\Windows.old" /grant *S-1-5-32-544:F /t >nul 2>&1
rd /s /q "%SystemDrive%\Windows.old" >nul 2>&1
vssadmin delete shadows /all /quiet >nul 2>&1
Dism /Online /Cleanup-Image /StartComponentCleanup /ResetBase >nul 2>&1
echo.
echo Cleanup finished.
pause
goto :mainMenu

:ClearContents
set "TARGET=%~1"
if exist "%TARGET%\" (
    del /f /q /s "%TARGET%\*" >nul 2>&1
    for /d %%D in ("%TARGET%\*") do rd /s /q "%%~fD" >nul 2>&1
)
exit /b
:: FUNCTION: Test CS2 Installation Detection
:: ============================================================================
:testCS2Detection
cls
echo ===============================================================================
echo                        CS2 INSTALLATION DETECTION TEST
echo ===============================================================================
echo.
echo Testing automatic CS2 installation detection...
echo.

call :detectCS2Installation
if defined CS2_DETECTED_PATH (
    echo [SUCCESS] CS2 installation detected at:
    echo !CS2_DETECTED_PATH!
    echo.
    echo Configuration path: !CS2_CFG_PATH!
    echo Binary path: !CS2_BIN_PATH!
) else (
    echo [WARNING] CS2 installation could not be automatically detected.
    echo You will need to manually specify paths when using options 4 and 6.
)

echo.
echo ===============================================================================
echo                           DEBUG PAUSE POINT
echo ===============================================================================
echo.
echo [DEBUG] CS2 detection process completed. Script paused for debugging.
echo This pause was added to prevent crashes during multi-drive scanning.
echo.
echo Current detection results:
if defined CS2_DETECTED_PATH (
    echo   CS2_DETECTED_PATH: !CS2_DETECTED_PATH!
    echo   CS2_CFG_PATH: !CS2_CFG_PATH!
    echo   CS2_BIN_PATH: !CS2_BIN_PATH!
) else (
    echo   CS2_DETECTED_PATH: [NOT SET]
    echo   CS2_CFG_PATH: [NOT SET]
    echo   CS2_BIN_PATH: [NOT SET]
)
echo.
echo Press any key to continue to main menu...
pause >nul
goto :mainMenu

:: ============================================================================
:: FUNCTION: Detect CS2 Installation
:: ============================================================================
:detectCS2Installation
echo ===============================================================================
echo                        DEBUG: STARTING CS2 DETECTION
echo ===============================================================================
echo.
echo [DEBUG] Beginning CS2 installation detection process...
echo.

:: First, try to get Steam path from registry
echo [STEP 1] Checking Windows Registry for Steam installation...
call :getSteamPathFromRegistry
if defined STEAM_PATH (
    echo [SUCCESS] Found Steam installation at: !STEAM_PATH!
    echo [DEBUG] Testing main Steam directory for CS2...
    set "test_path=!STEAM_PATH!\steamapps\common\Counter-Strike Global Offensive"
    call :validateCS2PathDirect
    if defined CS2_DETECTED_PATH (
        echo [DEBUG] CS2 found in main Steam directory! Returning to caller...
        exit /b 0
    )

    :: Check Steam library folders from libraryfolders.vdf
    echo [STEP 2] Checking Steam library folders from libraryfolders.vdf...
    call :checkSteamLibraryFolders "!STEAM_PATH!"
    if defined CS2_DETECTED_PATH (
        echo [DEBUG] CS2 found in Steam library folder! Displaying results...
        echo.
        echo ===============================================================================
        echo                    DEBUG: CS2 FOUND IN STEAM LIBRARY
        echo ===============================================================================
        echo.
        echo [SUCCESS] CS2 installation found in Steam library!
        echo.
        echo Detection Details:
        echo   Detected Path: !CS2_DETECTED_PATH!
        echo   Config Path:   !CS2_CFG_PATH!
        echo   Binary Path:   !CS2_BIN_PATH!
        echo.
        echo [DEBUG] Steam library detection completed successfully.
        echo Press any key to continue and return to test function...
        pause >nul
        exit /b 0
    )
) else (
    echo [WARNING] Steam installation not found in Windows Registry
)

:: If registry and library folders failed, try common Steam locations on C: drive
echo [STEP 3] Checking common Steam installation directories on C: drive...

echo [DEBUG] Testing: C:\Program Files (x86)\Steam\...
set "test_path=C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive"
call :validateCS2PathDirect
if defined CS2_DETECTED_PATH (
    echo [DEBUG] CS2 found in Program Files (x86)! Returning to caller...
    exit /b 0
)

echo [DEBUG] Testing: C:\Steam\...
set "test_path=C:\Steam\steamapps\common\Counter-Strike Global Offensive"
call :validateCS2PathDirect
if defined CS2_DETECTED_PATH (
    echo [DEBUG] CS2 found in C:\Steam! Returning to caller...
    exit /b 0
)

echo [DEBUG] Testing: C:\Program Files\Steam\...
set "test_path=C:\Program Files\Steam\steamapps\common\Counter-Strike Global Offensive"
call :validateCS2PathDirect
if defined CS2_DETECTED_PATH (
    echo [DEBUG] CS2 found in Program Files! Returning to caller...
    exit /b 0
)

:: If still not found, scan all available drives
echo [STEP 4] Scanning all available drives for CS2 installation...
echo [DEBUG] About to start multi-drive scanning process...
echo [WARNING] This is where crashes have been reported - adding debug pauses...
echo.
echo Press any key to continue with multi-drive scanning...
pause >nul

call :scanAllDrivesForCS2
if defined CS2_DETECTED_PATH (
    echo [DEBUG] CS2 found during multi-drive scan! Returning to caller...
    exit /b 0
)

echo [WARNING] Could not automatically detect CS2 installation.
echo [DEBUG] All detection methods exhausted - no CS2 installation found.
exit /b 1

:: ============================================================================
:: FUNCTION: Get Steam Path from Registry
:: ============================================================================
:getSteamPathFromRegistry
setlocal EnableDelayedExpansion
set "STEAM_PATH="

echo Checking Windows Registry for Steam installation...

:: Try to get Steam path from registry (64-bit)
for /f "tokens=2*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Valve\Steam" /v InstallPath 2^>nul') do (
    set "STEAM_PATH=%%b"
)

:: If not found, try 32-bit registry
if not defined STEAM_PATH (
    for /f "tokens=2*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\Valve\Steam" /v InstallPath 2^>nul') do (
        set "STEAM_PATH=%%b"
    )
)

:: Try current user registry as fallback
if not defined STEAM_PATH (
    for /f "tokens=2*" %%a in ('reg query "HKEY_CURRENT_USER\SOFTWARE\Valve\Steam" /v SteamPath 2^>nul') do (
        set "STEAM_PATH=%%b"
        :: Replace forward slashes with backslashes if needed
        set "STEAM_PATH=!STEAM_PATH:/=\!"
    )
)

:: Return the value to the calling environment
endlocal & set "STEAM_PATH=%STEAM_PATH%"
exit /b 0

:: ============================================================================
:: FUNCTION: Check Steam Library Folders
:: ============================================================================
:checkSteamLibraryFolders
setlocal EnableDelayedExpansion
set "steam_path=%~1"
set "vdf_file=!steam_path!\config\libraryfolders.vdf"

echo Checking Steam library configuration file: !vdf_file!

if not exist "!vdf_file!" (
    echo Steam library configuration file not found.
    endlocal
    exit /b 1
)

echo Parsing Steam library folders...
set "library_count=0"

:: Use a safer approach to read the VDF file
for /f "usebackq delims=" %%a in ("!vdf_file!") do (
    set "line=%%a"
    :: Look for lines containing "path" (case insensitive)
    echo "!line!" | findstr /i /c:"path" >nul 2>&1
    if !errorlevel! equ 0 (
        :: Extract path using a more robust method
        set "temp_line=!line!"
        :: Remove tabs and extra spaces
        set "temp_line=!temp_line:	= !"

        :: Look for the path value after "path"
        for /f "tokens=1,2,3,4,5,6,7,8,9" %%i in ("!temp_line!") do (
            set "potential_path=%%j"
            if not "!potential_path!"=="" (
                :: Clean up the path (remove quotes)
                set "potential_path=!potential_path:"=!"
                :: Replace forward slashes with backslashes
                set "potential_path=!potential_path:/=\!"

                :: Validate this looks like a real path
                if exist "!potential_path!" (
                    set /a "library_count=!library_count!+1" 2>nul
                    if errorlevel 1 (
                        echo [WARNING] Arithmetic error in library counting, using fallback
                        set "library_count=1"
                    )
                    echo Found Steam library !library_count!: !potential_path!

                    :: Check if CS2 exists in this library
                    set "test_path=!potential_path!\steamapps\common\Counter-Strike Global Offensive"
                    call :validateCS2PathDirectSafe
                    if defined CS2_DETECTED_PATH (
                        echo [SUCCESS] CS2 found in Steam library: !potential_path!
                        :: Properly preserve variables across endlocal using individual for loops
                        for %%a in ("!CS2_DETECTED_PATH!") do (
                            for %%b in ("!CS2_CFG_PATH!") do (
                                for %%c in ("!CS2_BIN_PATH!") do (
                                    endlocal
                                    set "CS2_DETECTED_PATH=%%~a"
                                    set "CS2_CFG_PATH=%%~b"
                                    set "CS2_BIN_PATH=%%~c"
                                )
                            )
                        )
                        exit /b 0
                    )
                )
            )
        )
    )
)

if !library_count! equ 0 (
    echo No valid Steam library folders found in configuration file.
) else (
    echo Checked !library_count! Steam library folders - no CS2 installation found.
)
endlocal
exit /b 1

:: ============================================================================
:: FUNCTION: Scan All Drives for CS2
:: ============================================================================
:scanAllDrivesForCS2
:: Don't use setlocal here to avoid variable scope issues

echo ===============================================================================
echo                      DEBUG: MULTI-DRIVE SCANNING STARTED
echo ===============================================================================
echo.
echo [DEBUG] Starting multi-drive scanning process...
echo [DEBUG] This function has been identified as a potential crash point.
echo.

echo [DEBUG] Detecting available drives...
set "drive_list="
set "drive_count=0"

:: Use a more reliable method to get drive letters with better error handling
for %%d in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if exist "%%d:\" (
        echo Checking drive %%d: for type...
        :: Check if it's a fixed drive (not CD-ROM, network, etc.) with error handling
        set "is_fixed_drive=0"
        for /f "skip=1 tokens=2" %%t in ('wmic logicaldisk where "DeviceID='%%d:'" get DriveType 2^>nul ^| findstr /r "^[0-9]"') do (
            if "%%t"=="3" (
                set "is_fixed_drive=1"
            )
        )

        :: Fallback method if wmic fails - assume it's a fixed drive if it exists and is accessible
        if "!is_fixed_drive!"=="0" (
            dir "%%d:\" >nul 2>&1
            if not errorlevel 1 (
                echo Drive %%d: appears to be accessible, treating as fixed drive
                set "is_fixed_drive=1"
            )
        )

        if "!is_fixed_drive!"=="1" (
            set "drive_list=!drive_list! %%d:"
            set /a "drive_count=!drive_count!+1" 2>nul
            if errorlevel 1 (
                echo [WARNING] Arithmetic error in drive counting, using fallback method
                set "drive_count=1"
                for %%x in (!drive_list!) do set /a "drive_count=!drive_count!+1" 2>nul
            )
            echo Added drive %%d: to scan list ^(count: !drive_count!^)
        )
    )
)

if !drive_count! equ 0 (
    echo No fixed drives found for scanning.
    echo Attempting fallback scan of common drives...
    :: Fallback - scan C, D, E drives regardless
    set "drive_list= C: D: E:"
    set "drive_count=3"
    echo Using fallback drive list: !drive_list!
)

echo [DEBUG] Found !drive_count! drives to scan: !drive_list!
echo.
echo [DEBUG] About to start scanning each drive individually...
echo [WARNING] If the script crashes, it will likely happen during this loop.
echo.
echo Press any key to start drive-by-drive scanning...
pause >nul

:: Check each drive with timeout protection
set "scanned_count=0"
echo [DEBUG] Starting drive scanning loop...
for %%d in (!drive_list!) do (
    set "drive=%%d"
    set /a "scanned_count=!scanned_count!+1" 2>nul
    if errorlevel 1 set "scanned_count=1"
    echo.
    echo ===============================================================================
    echo [!scanned_count!/!drive_count!] SCANNING DRIVE !drive! FOR CS2
    echo ===============================================================================
    echo [DEBUG] Current drive: !drive!
    echo [DEBUG] Scan progress: !scanned_count! of !drive_count! drives

    :: Check common Steam library locations with error handling
    echo [DEBUG] Checking 6 common Steam locations on drive !drive!...

    :: Priority 1: SteamLibrary (most common for secondary drives)
    echo [DEBUG] [1/6] Checking: !drive!\SteamLibrary\...
    call :checkDriveLocation "!drive!" "SteamLibrary"
    if defined CS2_DETECTED_PATH (
        echo [SUCCESS] CS2 found on drive !drive! in SteamLibrary folder!
        echo [DEBUG] Exiting multi-drive scan - CS2 found!
        exit /b 0
    )

    :: Priority 2: Games\SteamLibrary (alternative common pattern)
    echo [DEBUG] [2/6] Checking: !drive!\Games\SteamLibrary\...
    call :checkDriveLocation "!drive!" "Games\SteamLibrary"
    if defined CS2_DETECTED_PATH (
        echo [SUCCESS] CS2 found on drive !drive! in Games\SteamLibrary folder!
        echo [DEBUG] Exiting multi-drive scan - CS2 found!
        exit /b 0
    )

    :: Priority 3: Steam (root Steam folder)
    echo [DEBUG] [3/6] Checking: !drive!\Steam\...
    call :checkDriveLocation "!drive!" "Steam"
    if defined CS2_DETECTED_PATH (
        echo [SUCCESS] CS2 found on drive !drive! in Steam folder!
        echo [DEBUG] Exiting multi-drive scan - CS2 found!
        exit /b 0
    )

    :: Priority 4: Program Files (x86)\Steam (standard Windows location)
    echo [DEBUG] [4/6] Checking: !drive!\Program Files (x86)\Steam\...
    call :checkDriveLocation "!drive!" "Program Files (x86)\Steam"
    if defined CS2_DETECTED_PATH (
        echo [SUCCESS] CS2 found on drive !drive! in Program Files (x86)!
        echo [DEBUG] Exiting multi-drive scan - CS2 found!
        exit /b 0
    )

    :: Priority 5: Program Files\Steam (64-bit Steam installation)
    echo [DEBUG] [5/6] Checking: !drive!\Program Files\Steam\...
    call :checkDriveLocation "!drive!" "Program Files\Steam"
    if defined CS2_DETECTED_PATH (
        echo [SUCCESS] CS2 found on drive !drive! in Program Files!
        echo [DEBUG] Exiting multi-drive scan - CS2 found!
        exit /b 0
    )

    :: Priority 6: Games\Steam (alternative Games folder pattern)
    echo [DEBUG] [6/6] Checking: !drive!\Games\Steam\...
    call :checkDriveLocation "!drive!" "Games\Steam"
    if defined CS2_DETECTED_PATH (
        echo [SUCCESS] CS2 found on drive !drive! in Games\Steam folder!
        echo [DEBUG] Exiting multi-drive scan - CS2 found!
        exit /b 0
    )

    echo [DEBUG] Drive !drive! scan completed - no CS2 installation found
    echo [DEBUG] Moving to next drive...
    echo.
)

echo ===============================================================================
echo                    DEBUG: MULTI-DRIVE SCANNING COMPLETED
echo ===============================================================================
echo.
echo [DEBUG] Multi-drive scanning process completed successfully!
echo [DEBUG] Scanned !scanned_count! drives - no CS2 installation found.
echo [DEBUG] No crashes occurred during the scanning process.
echo.
echo [DEBUG] Returning to main detection function...
exit /b 1

:: ============================================================================
:: FUNCTION: Check Drive Location (Helper for drive scanning)
:: ============================================================================
:checkDriveLocation
:: Don't use setlocal here to avoid variable scope issues
set "drive=%~1"
set "location=%~2"
set "full_path=%drive%\%location%\steamapps\common\Counter-Strike Global Offensive"

:: Quick existence check first
if exist "%full_path%" (
    set "test_path=%full_path%"
    call :validateCS2PathDirectSafe
    if defined CS2_DETECTED_PATH (
        exit /b 0
    )
)

exit /b 1

:: ============================================================================
:: FUNCTION: Safe CS2 Path Validation (with error handling)
:: ============================================================================
:validateCS2PathDirectSafe
:: Don't use setlocal here to avoid variable scope issues
:: The calling function will handle the scope

:: Don't echo every check to reduce noise
if not exist "!test_path!" (
    exit /b 1
)

:: Check for key CS2 files/directories with error handling
if not exist "!test_path!\game" (
    exit /b 1
)
if not exist "!test_path!\game\csgo" (
    exit /b 1
)
if not exist "!test_path!\game\bin\win64" (
    exit /b 1
)

:: Path is valid - set variables in current scope
set "CS2_DETECTED_PATH=!test_path!"
set "CS2_CFG_PATH=!test_path!\game\csgo\cfg"
set "CS2_BIN_PATH=!test_path!\game\bin\win64"
echo [SUCCESS] Valid CS2 installation found at: !test_path!
echo [DEBUG] CS2 paths set - returning to calling function
exit /b 0

:: ============================================================================
:: FUNCTION: Validate CS2 Path (Direct - uses test_path variable)
:: ============================================================================
:validateCS2PathDirect
echo Checking path: !test_path!

if not exist "!test_path!" (
    echo Path does not exist: !test_path!
    exit /b 1
)

:: Check for key CS2 files/directories
if not exist "!test_path!\game" (
    echo Missing 'game' directory in: !test_path!
    exit /b 1
)
if not exist "!test_path!\game\csgo" (
    echo Missing 'game\csgo' directory in: !test_path!
    exit /b 1
)
if not exist "!test_path!\game\bin\win64" (
    echo Missing 'game\bin\win64' directory in: !test_path!
    exit /b 1
)

:: Path is valid - set global variables
set "CS2_DETECTED_PATH=!test_path!"
set "CS2_CFG_PATH=!test_path!\game\csgo\cfg"
set "CS2_BIN_PATH=!test_path!\game\bin\win64"
echo [SUCCESS] Valid CS2 installation found at: !test_path!
echo.
echo ===============================================================================
echo                        DEBUG: CS2 INSTALLATION FOUND
echo ===============================================================================
echo.
echo [DEBUG] CS2 installation successfully detected and validated!
echo.
echo Detection Details:
echo   Detected Path: !test_path!
echo   Config Path:   !CS2_CFG_PATH!
echo   Binary Path:   !CS2_BIN_PATH!
echo.
echo Validation Status:
echo   - Main directory exists: YES
echo   - game folder exists: YES
echo   - game\csgo folder exists: YES
echo   - game\bin\win64 folder exists: YES
echo.
echo [DEBUG] Pausing to prevent automatic script closure...
echo Press any key to continue with detection process...
pause >nul
exit /b 0

:: ============================================================================
:: FUNCTION: Validate CS2 Path (Parameter-based)
:: ============================================================================
:validateCS2Path
set "test_path=%*"

echo Checking path: %test_path%

if not exist "%test_path%" (
    echo Path does not exist: %test_path%
    exit /b 1
)

:: Check for key CS2 files/directories
if not exist "%test_path%\game" (
    echo Missing 'game' directory in: %test_path%
    exit /b 1
)
if not exist "%test_path%\game\csgo" (
    echo Missing 'game\csgo' directory in: %test_path%
    exit /b 1
)
if not exist "%test_path%\game\bin\win64" (
    echo Missing 'game\bin\win64' directory in: %test_path%
    exit /b 1
)

:: Path is valid - set global variables
set "CS2_DETECTED_PATH=%test_path%"
set "CS2_CFG_PATH=%test_path%\game\csgo\cfg"
set "CS2_BIN_PATH=%test_path%\game\bin\win64"
echo [SUCCESS] Valid CS2 installation found at: %test_path%
exit /b 0

:: ============================================================================
:: FUNCTION: Prompt for Path Selection
:: ============================================================================
:promptPathSelection
set "path_type=%~1"
set "return_var=%~2"

echo ===============================================================================
echo                          CS2 PATH SELECTION
echo ===============================================================================
echo.
echo Choose how to specify your CS2 %path_type% directory:
echo.
echo   [1] Auto-detect CS2 installation (Recommended)
echo   [2] Manually enter path
echo.
set /p "path_choice=Select option (1-2): "

if "%path_choice%"=="1" (
    echo.
    echo Attempting auto-detection...
    call :detectCS2Installation
    if defined CS2_DETECTED_PATH (
        if "%path_type%"=="configuration" (
            set "selected_path=!CS2_CFG_PATH!"
        ) else if "%path_type%"=="binary" (
            set "selected_path=!CS2_BIN_PATH!"
        )
        echo.
        echo [SUCCESS] Auto-detected path: !selected_path!
        echo.
        set /p "confirm=Use this path? (y/n): "
        if /i "!confirm!"=="y" (
            set "%return_var%=!selected_path!"
            exit /b 0
        )
    ) else (
        echo [WARNING] Auto-detection failed. Falling back to manual entry.
    )
) else if "%path_choice%"=="2" (
    echo.
    echo Manual path entry selected.
) else (
    echo [WARNING] Invalid selection. Defaulting to auto-detection.
    echo.
    echo Attempting auto-detection...
    call :detectCS2Installation
    if defined CS2_DETECTED_PATH (
        if "%path_type%"=="configuration" (
            set "selected_path=!CS2_CFG_PATH!"
        ) else if "%path_type%"=="binary" (
            set "selected_path=!CS2_BIN_PATH!"
        )
        echo.
        echo [SUCCESS] Auto-detected path: !selected_path!
        echo.
        set /p "confirm=Use this path? (y/n): "
        if /i "!confirm!"=="y" (
            set "%return_var%=!selected_path!"
            exit /b 0
        )
    ) else (
        echo [WARNING] Auto-detection failed. Falling back to manual entry.
    )
)

:: Manual path entry
echo.
echo Enter the full path to your CS2 %path_type% directory:
echo.
if "%path_type%"=="configuration" (
    echo Example: C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg
) else if "%path_type%"=="binary" (
    echo Example: C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\bin\win64
)
echo.
set /p "manual_path=Enter path: "

if not defined manual_path (
    echo [ERROR] No path entered. Operation cancelled.
    exit /b 1
)

:: Remove quotes if present
set "manual_path=!manual_path:"=!"

set "%return_var%=!manual_path!"
exit /b 0

:: ============================================================================
:: FUNCTION: Validate and Create Directory
:: ============================================================================
:validateAndCreateDirectory
setlocal EnableDelayedExpansion
set "target_dir=%~1"
set "dir_type=%~2"

echo.
echo Validating !dir_type! directory: !target_dir!

:: Check if directory exists
if not exist "!target_dir!" (
    echo.
    echo [WARNING] Directory does not exist: !target_dir!
    set /p "create=Create directory? (y/n): "
    if /i "!create!"=="y" (
        echo Creating directory: !target_dir!
        mkdir "!target_dir!" 2>nul
        if errorlevel 1 (
            echo [ERROR] Failed to create directory: !target_dir!
            echo Please check permissions and try again.
            echo.
            echo Attempting to create parent directories...
            md "!target_dir!" 2>nul
            if errorlevel 1 (
                echo [ERROR] Still failed to create directory.
                echo Please manually create the directory or check permissions.
                endlocal
                exit /b 1
            )
        )
        echo [SUCCESS] Directory created: !target_dir!
    ) else (
        echo Operation cancelled.
        endlocal
        exit /b 1
    )
)

:: Additional validation for CS2 directories
if "!dir_type!"=="configuration" (
    :: Check if this looks like a valid CS2 cfg directory
    :: The cfg directory should be inside csgo folder, so parent should be named 'csgo'
    for %%i in ("!target_dir!\..") do set "parent_name=%%~ni"
    if not "!parent_name!"=="csgo" (
        echo [WARNING] This doesn't appear to be a valid CS2 configuration directory.
        echo Expected the cfg directory to be inside a 'csgo' folder.
        echo Current path: !target_dir!
        set /p "continue=Continue anyway? (y/n): "
        if /i not "!continue!"=="y" (
            endlocal
            exit /b 1
        )
    )
) else if "!dir_type!"=="binary" (
    :: Check if this looks like a valid CS2 binary directory
    :: The win64 directory should be inside bin folder, which is inside game folder
    :: So we check if game\csgo exists relative to the bin directory
    set "game_dir=!target_dir!\..\..\"
    if not exist "!game_dir!\csgo" (
        echo [WARNING] This doesn't appear to be a valid CS2 binary directory.
        echo Expected to find 'csgo' folder in the game directory.
        echo Current path: !target_dir!
        set /p "continue=Continue anyway? (y/n): "
        if /i not "!continue!"=="y" (
            endlocal
            exit /b 1
        )
    )
)

echo [SUCCESS] Directory validated: !target_dir!
endlocal
exit /b 0

:: ============================================================================
:: FUNCTION: Cache Cleaning (merged former options 1-3)
:: Rebuilt cleaning logic: NVIDIA/DXCache folders were not clearing properly
:: because locked/hidden/read-only attributes and permission issues silently
:: broke plain "del". Every target below is now cleared with an attrib fix +
:: permission grant + del + PowerShell force-remove, and verified afterward.
:: ============================================================================
:cacheCleaning
cls
echo ===============================================================================
echo                              CACHE CLEANING
echo ===============================================================================
set "CACHE_STEP=0"
echo.
echo This combines the old options 1-3 into one step:
echo   1. Wipe DirectX/NVIDIA shader caches (rebuilt, more reliable cleaning)
echo   2. Delete CS2's own compiled shaders_* files + tell you to verify files
echo   3. Run Windows Disk Cleanup targeted at "DirectX Shader Cache"
echo   4. Open Steam Console with shader_build 730 ready to paste
echo.
call :pressAnyKey

cls
echo ===============================================================================
echo                   STEP 1/4: WIPING SHADER / NVIDIA CACHES
echo ===============================================================================
echo.

call :clearDirContents "%LOCALAPPDATA%\D3DSCache" "DirectX Shader Cache"
set /a CACHE_STEP+=1
call :drawCacheProgress !CACHE_STEP! 9
call :clearDirContents "%LOCALAPPDATA%\NVIDIA" "NVIDIA Local Cache (covers DXCache/GLCache)"
set /a CACHE_STEP+=1
call :drawCacheProgress !CACHE_STEP! 9
call :clearDirContents "%LOCALAPPDATA%\Temp" "Local Temp Files"
set /a CACHE_STEP+=1
call :drawCacheProgress !CACHE_STEP! 9
call :clearDirContents "%LOCALAPPDATA%\NVIDIA Corporation\NV_Cache" "NVIDIA NV_Cache"
set /a CACHE_STEP+=1
call :drawCacheProgress !CACHE_STEP! 9
call :clearDirContents "%LOCALAPPDATA%\NVIDIA\DXCache" "NVIDIA DXCache (explicit)"
set /a CACHE_STEP+=1
call :drawCacheProgress !CACHE_STEP! 9
call :clearDirContents "%LOCALAPPDATA%\NVIDIA\GLCache" "NVIDIA GLCache (explicit)"
set /a CACHE_STEP+=1
call :drawCacheProgress !CACHE_STEP! 9
call :clearDirContents "%USERPROFILE%\AppData\LocalLow\NVIDIA\DXCache" "NVIDIA LocalLow DXCache"
set /a CACHE_STEP+=1
call :drawCacheProgress !CACHE_STEP! 9
call :clearDirContents "%USERPROFILE%\AppData\LocalLow\NVIDIA\PerDriverVersion\DXCache" "NVIDIA LocalLow DXCache (PerDriverVersion)"
set /a CACHE_STEP+=1
call :drawCacheProgress !CACHE_STEP! 9
call :clearDirContents "%USERPROFILE%\AppData\Roaming\NVIDIA\ComputeCache" "NVIDIA ComputeCache"
set /a CACHE_STEP+=1
call :drawCacheProgress !CACHE_STEP! 9

echo.
echo [SUCCESS] Step 1 complete.
call :pressAnyKey

cls
echo ===============================================================================
echo                 STEP 2/4: REMOVING CS2 COMPILED SHADER FILES
echo ===============================================================================
echo.
echo Locating your Counter-Strike 2 installation folder...
echo.

call :findCS2InstallQuiet
if not defined CS2_DETECTED_PATH (
    echo [WARNING] Could not auto-detect your CS2 installation.
    echo.
    echo Enter the full path to your "Counter-Strike Global Offensive" folder.
    echo Example: C:\Program Files ^(x86^)\Steam\steamapps\common\Counter-Strike Global Offensive
    echo.
    set /p "manual_cs2_path=Enter path (leave empty to skip this step): "
    if defined manual_cs2_path (
        set "manual_cs2_path=!manual_cs2_path:"=!"
        set "CS2_DETECTED_PATH=!manual_cs2_path!"
    )
) else (
    echo [SUCCESS] CS2 found at: !CS2_DETECTED_PATH!
)

if defined CS2_DETECTED_PATH (
    set "shaders_deleted=0"
    if exist "!CS2_DETECTED_PATH!\game\csgo" (
        echo Deleting shaders_* files from: !CS2_DETECTED_PATH!\game\csgo
        del /f /q "!CS2_DETECTED_PATH!\game\csgo\shaders_*" >nul 2>&1
        set "shaders_deleted=1"
    ) else (
        echo [INFO] Folder not found, skipping: !CS2_DETECTED_PATH!\game\csgo
    )
    if exist "!CS2_DETECTED_PATH!\game\core" (
        echo Deleting shaders_* files from: !CS2_DETECTED_PATH!\game\core
        del /f /q "!CS2_DETECTED_PATH!\game\core\shaders_*" >nul 2>&1
        set "shaders_deleted=1"
    ) else (
        echo [INFO] Folder not found, skipping: !CS2_DETECTED_PATH!\game\core
    )
    if "!shaders_deleted!"=="1" (
        echo.
        echo [SUCCESS] Compiled shader files removed.
    )
    echo.
    echo [ACTION REQUIRED] Now go into Steam and run a file integrity check:
    echo   Steam Library -^> Counter-Strike 2 -^> Properties -^> Installed Files
    echo   -^> "Verify integrity of game files"
) else (
    echo [INFO] No path provided - skipping CS2 shaders_* cleanup.
)

echo.
call :pressAnyKey

cls
echo ===============================================================================
echo             STEP 3/4: DISK CLEANUP - DIRECTX SHADER CACHE
echo ===============================================================================
echo.
echo Configuring Windows Disk Cleanup to target only "DirectX Shader Cache"...

set "SAGESET_ID=65"
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\DirectX Shader Cache" /v StateFlags0065 /t REG_DWORD /d 2 /f >nul 2>&1
if !errorlevel! equ 0 (
    echo Running: cleanmgr /sagerun:65
    cleanmgr /sagerun:65
    echo.
    echo [SUCCESS] Disk Cleanup pass for DirectX Shader Cache completed.
) else (
    echo [WARNING] Could not preconfigure Disk Cleanup ^(requires administrator rights^).
    echo Opening Disk Cleanup manually instead - please tick "DirectX Shader Cache"
    echo in the list and click OK.
    cleanmgr /d %SystemDrive%
)

echo.
call :pressAnyKey

goto :launchConsole

:drawCacheProgress
setlocal EnableDelayedExpansion
set /a "step=%~1, total=%~2, filled=step*20/total, percent=step*100/total"
set "bar="
for /L %%i in (1,1,20) do if %%i LEQ !filled! (set "bar=!bar!#") else (set "bar=!bar!.")
echo.
echo    Cache progress [!bar!] !percent! percent  ^(!step!/!total!^)
endlocal
exit /b 0
:: ============================================================================
:: FUNCTION: Clear Directory Contents (reliable - fixes locked/hidden files)
:: Parameters: %1=folder path, %2=friendly label
:: Deletes everything INSIDE the folder but keeps the folder itself, so apps
:: like NVIDIA/DirectX can recreate their cache structure normally.
:: ============================================================================
:clearDirContents
setlocal EnableDelayedExpansion
set "target_dir=%~1"
set "friendly_name=%~2"

if not exist "!target_dir!" (
    echo [SKIP] !friendly_name! - not found: !target_dir!
    endlocal
    exit /b 0
)

echo Clearing !friendly_name!: !target_dir!

:: Clear read-only/hidden/system attributes that silently block "del"
attrib -r -h -s "!target_dir!\*.*" /s /d >nul 2>&1

:: Make sure the current user has full permission on the folder
icacls "!target_dir!" /grant "%USERNAME%:(OI)(CI)F" /t /c /q >nul 2>&1

:: Delete files
del /f /s /q "!target_dir!\*.*" >nul 2>&1

:: Delete subfolders
for /d %%D in ("!target_dir!\*") do rd /s /q "%%D" >nul 2>&1

:: Final pass with PowerShell for anything the above couldn't touch
powershell -NoProfile -Command "Get-ChildItem -LiteralPath '!target_dir!' -Force -Recurse -ErrorAction SilentlyContinue | Sort-Object -Property FullName -Descending | Remove-Item -Force -Recurse -ErrorAction SilentlyContinue" >nul 2>&1

:: Verify
set "remaining=0"
for /f %%C in ('dir /a /b "!target_dir!" 2^>nul ^| find /c /v ""') do set "remaining=%%C"
if "!remaining!"=="0" (
    echo   [SUCCESS] !friendly_name! cleared.
) else (
    echo   [INFO] !friendly_name! mostly cleared - !remaining! item^(s^) still in use ^(normal if the app is running^).
)

endlocal
exit /b 0

:: ============================================================================
:: FUNCTION: Quiet CS2 Installation Auto-Detection (for Cache Cleaning)
:: Same detection strategy as :detectCS2Installation (registry -> Steam
:: library folders -> common install locations) reused via the existing
:: helper functions, but without the verbose debug output/pauses, so it can
:: run silently as part of Cache Cleaning. Falls back to nothing found so the
:: caller can prompt for a manual path.
:: ============================================================================
:findCS2InstallQuiet
set "CS2_DETECTED_PATH="
set "CS2_CFG_PATH="
set "CS2_BIN_PATH="

call :getSteamPathFromRegistry
if defined STEAM_PATH (
    set "test_path=!STEAM_PATH!\steamapps\common\Counter-Strike Global Offensive"
    call :validateCS2PathDirectSafe
    if defined CS2_DETECTED_PATH exit /b 0

    call :checkSteamLibraryFolders "!STEAM_PATH!"
    if defined CS2_DETECTED_PATH exit /b 0
)

for %%P in (
    "C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive"
    "C:\Steam\steamapps\common\Counter-Strike Global Offensive"
    "C:\Program Files\Steam\steamapps\common\Counter-Strike Global Offensive"
) do (
    if not defined CS2_DETECTED_PATH (
        set "test_path=%%~P"
        call :validateCS2PathDirectSafe
    )
)

exit /b 0

:: ============================================================================
:: NEW FUNCTION: Deep Clean Steam Cloud for CS2
:: ============================================================================
:deepCleanSteamCloud
cls
echo ===============================================================================
echo                    DEEP CLEAN STEAM CLOUD FOR CS2
echo ===============================================================================
echo.
echo [ADVANCED FEATURE - MAY 2026]
echo.
echo This procedure performs a complete Steam Cloud reset for Counter-Strike 2,
echo emulating a "fresh account" experience without losing your transaction history.
echo.
echo [WHAT IT DOES]
echo   ? Clears accumulated configuration bloat from Steam Cloud
echo   ? Removes legacy CS:GO settings that conflict with CS2
echo   ? Resets cloud synchronization to clean state
echo   ? Improves frame times and reduces input lag
echo.
echo [TECHNICAL EXPLANATION]
echo Over time, Steam Cloud accumulates outdated configs, workshop cache, and
echo conflicting cvars that Source 2 engine tries to load. This causes:
echo   - Frame time spikes
echo   - Increased input lag
echo   - Micro-stutters
echo   - Slower game startup
echo.
echo This is why new accounts feel "smoother" - they have no legacy data.
echo.
echo ===============================================================================
echo                          CRITICAL WARNINGS
echo ===============================================================================
echo.
echo [!] IMPORTANT REQUIREMENTS:
echo   1. Steam MUST be completely closed during this process
echo   2. CS2 MUST NOT be running
echo   3. You will need to reconfigure your in-game settings after
echo   4. Custom configs in cfg folder will be cleared
echo.
echo [!] WHAT WILL BE RESET:
echo   ? All in-game video/audio settings
echo   ? Crosshair settings
echo   ? Keybinds (except autoexec.cfg)
echo   ? Buy menu favorites
echo   ? Workshop map cache
echo.
echo [!] WHAT WILL BE PRESERVED:
echo   ? Your inventory and skins
echo   ? Your rank and stats
echo   ? Your friends list
echo   ? Your Steam account data
echo.
echo ===============================================================================
echo.
set /p "confirm1=Do you understand the risks and want to proceed? (y/n): "
if /i not "%confirm1%"=="y" (
    echo.
    echo Operation cancelled. Returning to main menu...
    timeout /t 2 >nul
    goto :mainMenu
)

echo.
echo ===============================================================================
echo                          FINAL CONFIRMATION
echo ===============================================================================
echo.
echo [LAST WARNING] This will reset your CS2 cloud data to factory state.
echo.
echo Type "RESET" (in capital letters) to confirm:
set /p "confirm2=Confirmation: "
if not "%confirm2%"=="RESET" (
    echo.
    echo Confirmation failed. Operation cancelled.
    timeout /t 2 >nul
    goto :mainMenu
)

echo.
echo ===============================================================================
echo                          STEP 1: VERIFY STEAM IS CLOSED
echo ===============================================================================
echo.
echo Checking if Steam is running...

:: Check if Steam is running
tasklist /FI "IMAGENAME eq steam.exe" 2>nul | find /I /N "steam.exe" >nul
if not errorlevel 1 (
    echo.
    echo [WARNING] Steam is currently running!
    echo Steam MUST be closed for this procedure to work correctly.
    echo.
    set /p "close_steam=Close Steam now? (y/n): "
    if /i "!close_steam!"=="y" (
        echo.
        echo Closing Steam...
        taskkill /F /IM steam.exe >nul 2>&1
        timeout /t 3 >nul
        
        :: Verify Steam is closed
        tasklist /FI "IMAGENAME eq steam.exe" 2>nul | find /I /N "steam.exe" >nul
        if not errorlevel 1 (
            echo [ERROR] Failed to close Steam. Please close it manually.
            echo.
            pause
            goto :mainMenu
        )
        echo [SUCCESS] Steam closed successfully.
    ) else (
        echo.
        echo Please close Steam manually and run this option again.
        pause
        goto :mainMenu
    )
) else (
    echo [SUCCESS] Steam is not running.
)

echo.
echo ===============================================================================
echo                          STEP 2: LOCATE STEAM USERDATA
echo ===============================================================================
echo.

:: Get Steam path - INLINE VERSION (no function call)
set "STEAM_PATH="

echo Checking Windows Registry for Steam installation...

:: Try to get Steam path from registry (64-bit)
for /f "tokens=2*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Valve\Steam" /v InstallPath 2^>nul') do (
    set "STEAM_PATH=%%b"
)

:: If not found, try 32-bit registry
if not defined STEAM_PATH (
    for /f "tokens=2*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\Valve\Steam" /v InstallPath 2^>nul') do (
        set "STEAM_PATH=%%b"
    )
)

:: Try current user registry as fallback
if not defined STEAM_PATH (
    for /f "tokens=2*" %%a in ('reg query "HKEY_CURRENT_USER\SOFTWARE\Valve\Steam" /v SteamPath 2^>nul') do (
        set "STEAM_PATH=%%b"
        :: Replace forward slashes with backslashes if needed
        set "STEAM_PATH=!STEAM_PATH:/=\!"
    )
)

if not defined STEAM_PATH (
    echo [ERROR] Could not detect Steam installation.
    echo.
    set /p "manual_steam=Enter Steam path manually (e.g., C:\Program Files (x86)\Steam): "
    set "STEAM_PATH=!manual_steam!"
    set "STEAM_PATH=!STEAM_PATH:"=!"
)

echo Steam path: !STEAM_PATH!
echo.

:: Check if userdata folder exists
set "USERDATA_PATH=!STEAM_PATH!\userdata"
if not exist "!USERDATA_PATH!" (
    echo [ERROR] Userdata folder not found at: !USERDATA_PATH!
    echo.
    pause
    goto :mainMenu
)

echo [SUCCESS] Userdata folder found.
echo.

:: List user folders
echo Detecting Steam user accounts...
echo.
set "USER_COUNT=0"
set "USER_1="
set "USER_2="
set "USER_3="
set "USER_4="
set "USER_5="

for /d %%d in ("!USERDATA_PATH!\*") do (
    set /a USER_COUNT+=1
    set "USER_!USER_COUNT!=%%~nxd"
    echo [!USER_COUNT!] User ID: %%~nxd
)

if !USER_COUNT! equ 0 (
    echo [ERROR] No user accounts found in userdata folder.
    pause
    goto :mainMenu
)

echo.
set "SELECTED_USER="
if !USER_COUNT! equ 1 (
    echo Only one account detected. Using: !USER_1!
    set "SELECTED_USER=!USER_1!"
) else (
    echo Multiple accounts detected.
    set /p "user_choice=Select account number (1-!USER_COUNT!): "
    
    :: Get selected user based on choice
    if "!user_choice!"=="1" set "SELECTED_USER=!USER_1!"
    if "!user_choice!"=="2" set "SELECTED_USER=!USER_2!"
    if "!user_choice!"=="3" set "SELECTED_USER=!USER_3!"
    if "!user_choice!"=="4" set "SELECTED_USER=!USER_4!"
    if "!user_choice!"=="5" set "SELECTED_USER=!USER_5!"
)

echo.
echo Selected User ID: !SELECTED_USER!

if not defined SELECTED_USER (
    echo [ERROR] Invalid selection or user not found.
    pause
    goto :mainMenu
)

set "CS2_CLOUD_PATH=!USERDATA_PATH!\!SELECTED_USER!\730"

:: Verify CS2 folder exists
if not exist "!CS2_CLOUD_PATH!" (
    echo.
    echo [ERROR] CS2 data folder not found for this user.
    echo Expected path: !CS2_CLOUD_PATH!
    echo.
    echo This could mean:
    echo   - CS2 has never been launched on this account
    echo   - Steam Cloud is disabled for CS2
    echo.
    pause
    goto :mainMenu
)

echo [SUCCESS] CS2 cloud data folder found.
echo Path: !CS2_CLOUD_PATH!
echo.

echo ===============================================================================
echo                          STEP 3: BACKUP CURRENT DATA
echo ===============================================================================
echo.

:: Create backup with timestamp
set "BACKUP_TIMESTAMP=%date:~-4%%date:~3,2%%date:~0,2%_%time:~0,2%%time:~3,2%%time:~6,2%"
set "BACKUP_TIMESTAMP=!BACKUP_TIMESTAMP: =0!"
set "BACKUP_PATH=%TEMP%\CS2_Cloud_Backup_!BACKUP_TIMESTAMP!"

echo Creating backup at: !BACKUP_PATH!
echo.

mkdir "!BACKUP_PATH!" >nul 2>&1
xcopy "!CS2_CLOUD_PATH!" "!BACKUP_PATH!" /E /I /H /Y >nul 2>&1

if errorlevel 1 (
    echo [WARNING] Backup creation failed. Continue anyway?
    set /p "continue_no_backup=Continue without backup? (y/n): "
    if /i not "!continue_no_backup!"=="y" goto :mainMenu
) else (
    echo [SUCCESS] Backup created successfully.
)

echo.
echo ===============================================================================
echo                          STEP 4: CLEAR CLOUD DATA
echo ===============================================================================
echo.

:: Step 4.1: Clear all files in remote folder (root level)
echo [STEP 4.1] Clearing files in remote folder...
set "REMOTE_PATH=!CS2_CLOUD_PATH!\remote"

if not exist "!REMOTE_PATH!" goto :noRemoteFolder

set "remote_files_found=0"
for %%f in ("!REMOTE_PATH!\*.*") do (
    if exist "%%f" (
        echo Clearing: remote\%%~nxf
        type nul > "%%f" 2>nul
        set "remote_files_found=1"
    )
)

if "!remote_files_found!"=="1" (
    echo [SUCCESS] Remote files nullified.
) else (
    echo [INFO] No files found in remote folder.
)
goto :afterRemoteCheck

:noRemoteFolder
echo [INFO] No remote folder found.

:afterRemoteCheck
echo.

:: Step 4.2: Clear all files in remote/cfg folder
echo [STEP 4.2] Clearing files in remote/cfg folder...
set "CFG_PATH=!CS2_CLOUD_PATH!\remote\cfg"

if not exist "!CFG_PATH!" goto :noRemoteCfgFolder

set "cfg_files_found=0"
for %%f in ("!CFG_PATH!\*.*") do (
    if exist "%%f" (
        echo Clearing: remote\cfg\%%~nxf
        type nul > "%%f" 2>nul
        set "cfg_files_found=1"
    )
)

if "!cfg_files_found!"=="1" (
    echo [SUCCESS] Remote/cfg files nullified.
) else (
    echo [INFO] No files found in remote/cfg folder.
)
goto :afterRemoteCfgCheck

:noRemoteCfgFolder
echo [INFO] No remote/cfg folder found.

:afterRemoteCfgCheck
echo.

:: Step 4.3: Nullify socache.dt in local folder
echo [STEP 4.3] Clearing socache.dt in local folder...
set "SOCACHE_FILE=!CS2_CLOUD_PATH!\local\socache.dt"

if exist "!SOCACHE_FILE!" (
    echo Clearing: local\socache.dt
    type nul > "!SOCACHE_FILE!" 2>nul
    echo [SUCCESS] socache.dt nullified.
) else (
    echo [INFO] socache.dt not found.
)
echo.

:: Step 4.4: Delete local/cfg folder completely
echo [STEP 4.4] Deleting local/cfg folder...
set "LOCAL_CFG_PATH=!CS2_CLOUD_PATH!\local\cfg"

if exist "!LOCAL_CFG_PATH!" (
    echo Deleting: local\cfg folder and all contents
    rd /S /Q "!LOCAL_CFG_PATH!" 2>nul
    if not exist "!LOCAL_CFG_PATH!" (
        echo [SUCCESS] local/cfg folder deleted.
    ) else (
        echo [WARNING] Failed to delete local/cfg folder completely.
    )
) else (
    echo [INFO] local/cfg folder not found.
)
    )
    
    :: Check if any .txt files exist (exclude . and ..)
    dir /b /a-d "!CFG_PATH!\*.txt" >nul 2>&1
    if not errorlevel 1 (
        for %%f in ("!CFG_PATH!\*.txt") do (
            echo Clearing: %%~nxf
            type nul > "%%f" 2>nul
            set "files_found=1"
        )
    )
    
    if "!files_found!"=="1" (
        echo [SUCCESS] Config files nullified.
    ) else (
        echo [INFO] No .cfg or .txt files found in remote/cfg folder.
    )
) else (
    echo [INFO] No remote/cfg folder found (this is normal for some accounts).
)
        )
    )
    
    :: Process .txt files
    for %%f in ("!CFG_PATH!\*.txt") do (
        if exist "%%f" (
            set "filename=%%~nxf"
            if not "!filename!"=="*.txt" (
                echo Clearing: %%~nxf
                type nul > "%%f" 2>nul
                set "files_found=1"
            )
        )
    )
    
    if "!files_found!"=="1" (
        echo [SUCCESS] Config files nullified.
    ) else (
        echo [INFO] No .cfg or .txt files found in remote/cfg folder.
    )
) else (
    echo [INFO] No remote/cfg folder found (this is normal for some accounts).
)

echo.
echo ===============================================================================
echo                          STEP 5: DELETE SYNC METADATA
echo ===============================================================================
echo.

echo Deleting remotecache.vdf...
if exist "!CS2_CLOUD_PATH!\remotecache.vdf" (
    del /F /Q "!CS2_CLOUD_PATH!\remotecache.vdf" >nul 2>&1
    echo [SUCCESS] remotecache.vdf deleted.
) else (
    echo [INFO] remotecache.vdf not found.
)

echo.
echo ===============================================================================
echo                          STEP 6: PREPARE FOR STEAM LAUNCH
echo ===============================================================================
echo.

echo [IMPORTANT] Next steps require manual interaction:
echo.
echo 1. Steam will be launched
echo 2. You will see "Steam Cloud Error" for CS2
echo 3. Click "Play" on CS2
echo 4. A sync conflict dialog will appear
echo 5. DO NOT CLOSE THE DIALOG YET
echo.
echo Press any key when ready to launch Steam...
pause >nul

echo.
echo Launching Steam...
start "" "!STEAM_PATH!\steam.exe"

echo.
echo Waiting for Steam to initialize (15 seconds)...
timeout /t 15 >nul

echo.
echo ===============================================================================
echo                          STEP 7: MANUAL INTERACTION REQUIRED
echo ===============================================================================
echo.
echo [ACTION REQUIRED] Please follow these steps EXACTLY:
echo.
echo 1. In Steam Library, find Counter-Strike 2
echo 2. You should see "Cloud Error" status
echo 3. Click the "Play" button
echo 4. A dialog will appear: "Steam Cloud Sync Conflict"
echo 5. DO NOT CLICK ANYTHING YET
echo.
echo Press any key AFTER you see the sync conflict dialog...
pause >nul

echo.
echo ===============================================================================
echo                          STEP 8: FINAL DELETION
echo ===============================================================================
echo.

echo [ACTION] Now, while the dialog is still open:
echo.
echo Deleting remote folder and remotecache.vdf...

if exist "!CS2_CLOUD_PATH!\remote" (
    rd /S /Q "!CS2_CLOUD_PATH!\remote" >nul 2>&1
    echo [SUCCESS] Remote folder deleted.
)

if exist "!CS2_CLOUD_PATH!\remotecache.vdf" (
    del /F /Q "!CS2_CLOUD_PATH!\remotecache.vdf" >nul 2>&1
    echo [SUCCESS] remotecache.vdf deleted again.
)

echo.
echo ===============================================================================
echo                          STEP 9: UPLOAD TO CLOUD
echo ===============================================================================
echo.
echo [CRITICAL] In the Steam Cloud Sync Conflict dialog:
echo.
echo SELECT THE SECOND OPTION:
echo "Upload local files to Steam Cloud"
echo.
echo [!] DO NOT select "Download from Steam Cloud"
echo [!] This will upload the EMPTY state to cloud, resetting it
echo.
echo After selecting "Upload to Steam Cloud":
echo   1. CS2 will launch
echo   2. Let it fully load to main menu
echo   3. Exit CS2 normally
echo   4. Steam will sync the new clean state
echo.
echo Press any key after you have completed these steps...
pause >nul

echo.
echo ===============================================================================
echo                          PROCEDURE COMPLETE
echo ===============================================================================
echo.
echo [SUCCESS] Steam Cloud deep clean procedure completed!
echo.
echo Your CS2 cloud data has been reset to a clean state.
echo.
echo [NEXT STEPS]
echo   1. Launch CS2 and reconfigure your settings
echo   2. Set up your crosshair, video, and audio settings
echo   3. Rebind keys if needed (or use autoexec.cfg)
echo   4. Test performance - you should notice improvements
echo.
echo [BACKUP LOCATION]
echo Your old data was backed up to:
echo !BACKUP_PATH!
echo.
echo [EXPECTED IMPROVEMENTS]
echo   ? Smoother frame times
echo   ? Reduced input lag
echo   ? Faster game startup
echo   ? No micro-stutters
echo   ? Better overall responsiveness
echo.
echo [ADDITIONAL OPTIMIZATIONS]
echo Consider also:
echo   ? Moving excess inventory items to storage accounts
echo   ? Using static avatar instead of animated
echo   ? Minimizing friends list on main gaming account
echo.
call :pressAnyKey
goto :mainMenu

:: ============================================================================
:: FUNCTION: Launch Steam Console
:: ============================================================================
:launchConsole
cls
echo Launching Steam Console...
echo.

:: Check if Steam is running
tasklist /FI "IMAGENAME eq steam.exe" 2>nul | find /I /N "steam.exe" >nul
if errorlevel 1 (
    echo [WARNING] Steam doesn't appear to be running.
    echo Please start Steam first, then try again.
    echo.
    set /p "continue=Continue anyway? (y/n): "
    if /i not "!continue!"=="y" goto :mainMenu
)

echo Opening Steam Console...
start steam://open/console

echo Waiting for Steam Console to load...
timeout /t 3 >nul

echo.
echo Copying command to clipboard: shader_build 730
echo shader_build 730 | clip

echo.
echo [INSTRUCTIONS]
echo 1. The Steam Console should now be open
echo 2. The command "shader_build 730" has been copied to your clipboard
echo 3. Paste it into the Steam Console and press Enter
echo.
call :pressAnyKey
goto :mainMenu

:: ============================================================================
:: FUNCTION: Get Manual CS2 Config Path
:: ============================================================================
:getManualCS2ConfigPath
echo.
echo Enter the full path to your CS2 configuration directory:
echo.
echo Example: C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\csgo\cfg
echo.
set /p "CS2_CFG_PATH=Enter path: "

if not defined CS2_CFG_PATH (
    echo [ERROR] No path entered. Operation cancelled.
    exit /b 1
)

:: Remove quotes if present
set "CS2_CFG_PATH=!CS2_CFG_PATH:"=!"

:: Validate CS2 config path
if not exist "!CS2_CFG_PATH!" (
    echo.
    echo [WARNING] Directory does not exist: !CS2_CFG_PATH!
    set /p "create=Create directory? (y/n): "
    if /i "!create!"=="y" (
        echo Creating directory: !CS2_CFG_PATH!
        mkdir "!CS2_CFG_PATH!" 2>nul
        if errorlevel 1 (
            echo [ERROR] Failed to create directory: !CS2_CFG_PATH!
            echo Please check permissions and try again.
            exit /b 1
        )
        echo [SUCCESS] Directory created: !CS2_CFG_PATH!
    ) else (
        echo Operation cancelled.
        exit /b 1
    )
)

echo [SUCCESS] CS2 configuration path set to: !CS2_CFG_PATH!
exit /b 0

:: ============================================================================
:: FUNCTION: Get Manual CS2 Binary Path
:: ============================================================================
:getManualCS2BinaryPath
echo.
echo Enter the full path to your CS2 binary directory:
echo.
echo Example: C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\game\bin\win64
echo.
set /p "CS2_BIN_PATH=Enter path: "

if not defined CS2_BIN_PATH (
    echo [ERROR] No path entered. Operation cancelled.
    exit /b 1
)

:: Remove quotes if present
set "CS2_BIN_PATH=!CS2_BIN_PATH:"=!"

:: Validate CS2 binary path
if not exist "!CS2_BIN_PATH!" (
    echo.
    echo [WARNING] Directory does not exist: !CS2_BIN_PATH!
    set /p "create=Create directory? (y/n): "
    if /i "!create!"=="y" (
        echo Creating directory: !CS2_BIN_PATH!
        mkdir "!CS2_BIN_PATH!" 2>nul
        if errorlevel 1 (
            echo [ERROR] Failed to create directory: !CS2_BIN_PATH!
            echo Please check permissions and try again.
            exit /b 1
        )
        echo [SUCCESS] Directory created: !CS2_BIN_PATH!
    ) else (
        echo Operation cancelled.
        exit /b 1
    )
)

echo [SUCCESS] CS2 binary path set to: !CS2_BIN_PATH!
exit /b 0

:: ============================================================================
:: FUNCTION: Add autoexec.cfg file
:: ============================================================================
:addAutoexec
cls
echo ===============================================================================
echo                            ADD AUTOEXEC.CFG FILE
echo ===============================================================================
echo.
echo [WARNING] Change your binds and custom values after adding the autoexec
echo.
call :pressAnyKey

:: First try auto-detection
echo Attempting to auto-detect CS2 installation...
call :detectCS2Installation

if defined CS2_CFG_PATH (
    echo.
    echo [SUCCESS] Auto-detected CS2 configuration path: !CS2_CFG_PATH!
    echo.
    set /p "confirm=Use this path? (y/n): "
    if /i not "!confirm!"=="y" (
        :: If user doesn't want to use auto-detected path, use manual entry
        call :getManualCS2ConfigPath
        if errorlevel 1 goto :mainMenu
    )
) else (
    echo.
    echo [WARNING] Could not auto-detect CS2 installation.
    echo You will need to manually specify the configuration path.
    echo.
    call :getManualCS2ConfigPath
    if errorlevel 1 goto :mainMenu
)

echo.
echo Downloading autoexec.cfg from GitHub...
call :downloadFile "https://raw.githubusercontent.com/er1nz/CS2-UTILITY/refs/heads/main/autoexec.cfg" "autoexec.cfg" "!CS2_CFG_PATH!"
if errorlevel 1 goto :mainMenu

echo.
echo [SUCCESS] autoexec.cfg has been created in "!CS2_CFG_PATH!"
call :pressAnyKey
goto :mainMenu

:: ============================================================================
:: FUNCTION: Add cs2.ini file
:: ============================================================================
:addCs2Ini
cls
echo ===============================================================================
echo                              ADD CS2.INI FILE
echo ===============================================================================
echo.
echo [WARNING] This procedure modifies game launch parameters that cannot be
echo set manually. This file was recently ported to CS2.
echo.
echo [SECURITY] This will NOT trigger VAC (Valve Anti-Cheat) bans.
echo.
call :pressAnyKey

:: First try auto-detection
echo Attempting to auto-detect CS2 installation...
call :detectCS2Installation

if defined CS2_BIN_PATH (
    echo.
    echo [SUCCESS] Auto-detected CS2 binary path: !CS2_BIN_PATH!
    echo.
    set /p "confirm=Use this path? (y/n): "
    if /i not "!confirm!"=="y" (
        :: If user doesn't want to use auto-detected path, use manual entry
        call :getManualCS2BinaryPath
        if errorlevel 1 goto :mainMenu
    )
) else (
    echo.
    echo [WARNING] Could not auto-detect CS2 installation.
    echo You will need to manually specify the binary path.
    echo.
    call :getManualCS2BinaryPath
    if errorlevel 1 goto :mainMenu
)

echo.
echo Downloading cs2.ini from GitHub...
call :downloadFile "https://raw.githubusercontent.com/er1nz/CS2-UTILITY/refs/heads/main/cs2.ini" "cs2.ini" "!CS2_BIN_PATH!"
if errorlevel 1 goto :mainMenu

echo.
echo [SUCCESS] cs2.ini has been created in "!CS2_BIN_PATH!"
call :pressAnyKey
goto :mainMenu

:: ============================================================================
:: FUNCTION: Run System Corruption Checker
:: ============================================================================
:runCorruptionChecker
cls
echo ===============================================================================
echo                          WINDOWS SYSTEM REPAIR
echo ===============================================================================
echo.
echo Scans fixed NTFS disks, runs DISM RestoreHealth, then SFC.
echo CHKDSK /scan may repair NTFS metadata online. DISM may use Windows Update.
echo No cache deletion, permission changes, event-log clearing or automatic restart.
echo This requires administrator privileges and may take a long time.
echo.
if not defined CORRUPTION_ELEVATED (
    set "confirm="
    set /p "confirm=Start system repair? (y/n): "
    if /i not "!confirm!"=="y" goto :mainMenu
)
set "CS2UTILITY_SOURCE=%~f0"
fltmc >nul 2>&1
if errorlevel 1 (
    if defined CORRUPTION_ELEVATED (
        echo [ERROR] Elevation did not provide administrator privileges.
        pause
        exit /b 1
    )
    echo Requesting administrator privileges...
    powershell.exe -NoLogo -NoProfile -Command "try { Start-Process -FilePath $env:CS2UTILITY_SOURCE -ArgumentList '--admin-corruption-checker' -Verb RunAs -Wait -ErrorAction Stop } catch { Write-Host ('[ERROR] Elevation cancelled or failed: ' + $_.Exception.Message); exit 1 }"
    if errorlevel 1 pause
    goto :mainMenu
)
set "REPAIR_TEMP=%TEMP_DIR%\Repair-%RANDOM%-%RANDOM%.ps1"
powershell.exe -NoLogo -NoProfile -Command "$ErrorActionPreference='Stop'; try { $lines=[IO.File]::ReadAllLines($env:CS2UTILITY_SOURCE, [Text.Encoding]::UTF8); $body=@($lines | Where-Object { $_.StartsWith('::REPAIR:') } | ForEach-Object { $_.Substring(9) }); if (-not $body.Count) { throw 'Embedded repair script is missing' }; [IO.File]::WriteAllText($env:REPAIR_TEMP, ($body -join [Environment]::NewLine), [Text.Encoding]::UTF8) } catch { Write-Host ('[ERROR] ' + $_.Exception.Message); exit 1 }"
if errorlevel 1 goto :repairFinished
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%REPAIR_TEMP%"
if errorlevel 1 echo [WARNING] Repair needs attention. Review the output above.
:repairFinished
del /f /q "%REPAIR_TEMP%" >nul 2>&1
pause
if defined CORRUPTION_ELEVATED exit /b
goto :mainMenu

:: ============================================================================
:: FUNCTION: Apply Steam Tweaks
:: ============================================================================
:applySteamTweaks
setlocal EnableDelayedExpansion
cls
echo ===============================================================================
echo                       STEAM PERFORMANCE TWEAKS
echo ===============================================================================
echo.
echo This tool will apply various performance tweaks to Steam:
echo.
echo Available options:
echo.
echo  [1] Apply Steam Registry Tweaks (Disable unnecessary features)
echo  [2] Install NoSteamWebHelper (Disable Steam CEF/Chromium)
echo  [3] Apply Steam Launch Options (Single Account)
echo  [4] Apply Steam Launch Options (Multi Account)
echo  [5] Return to Main Menu
echo.
echo ===============================================================================
set /p "tweak_choice=Select an option (1-5): "

:: Input validation
if not defined tweak_choice (
    call :showError "No option selected. Please try again."
    goto :applySteamTweaks
)

:: Remove any spaces and validate input
set "tweak_choice=!tweak_choice: =!"
if "!tweak_choice!"=="1" goto :applySteamRegistryTweaks
if "!tweak_choice!"=="2" goto :installNoSteamWebHelper
if "!tweak_choice!"=="3" goto :applySteamLaunchSingle
if "!tweak_choice!"=="4" goto :applySteamLaunchMulti
if "!tweak_choice!"=="5" (
    endlocal
    goto :mainMenu
)

call :showError "Invalid choice '!tweak_choice!'. Please select a number between 1-5."
goto :applySteamTweaks

:: ============================================================================
:: FUNCTION: Apply Steam Registry Tweaks
:: ============================================================================
:applySteamRegistryTweaks
setlocal EnableDelayedExpansion
cls
echo ===============================================================================
echo                    APPLYING STEAM REGISTRY TWEAKS
echo ===============================================================================
echo.
echo This will apply registry tweaks to optimize Steam performance:
echo.
echo Benefits:
echo  ? Disables unnecessary visual effects and animations
echo  ? Reduces CPU usage from Steam browser components
echo  ? Prevents Steam from starting with Windows
echo  ? Sets lower process priority for Steam components
echo.
echo [WARNING] This will modify Windows Registry settings for Steam.
echo.
set /p "confirm=Do you want to continue? (y/n): "
if /i not "%confirm%"=="y" goto :mainMenu

echo.
echo Downloading Steam_Performance.reg from GitHub...
call :downloadFile "https://raw.githubusercontent.com/er1nz/CS2-UTILITY/refs/heads/main/Steam_Performance.reg" "Steam_Performance.reg" "%TEMP_DIR%"
if errorlevel 1 goto :applySteamTweaks

echo.
echo [SUCCESS] Registry file downloaded successfully.
echo Opening registry file for import...

:: Run the registry file
start "" "%TEMP_DIR%\Steam_Performance.reg"

echo.
echo [INSTRUCTIONS]
echo 1. A Registry Editor prompt will appear
echo 2. Click "Yes" to apply the registry changes
echo 3. Click "OK" when complete
echo.
echo [NOTE] You may need to restart Steam for all changes to take effect.
echo.
call :pressAnyKey
endlocal
goto :applySteamTweaks

:: ============================================================================
:: FUNCTION: Apply Steam Launch Options (Single Account)
:: ============================================================================
:applySteamLaunchSingle
setlocal EnableDelayedExpansion
cls
echo ===============================================================================
echo                STEAM LAUNCH OPTIONS (SINGLE ACCOUNT)
echo ===============================================================================
echo.
echo This will create a shortcut with optimized Steam launch options for single account use:
echo.
echo Launch options:
echo -dev -console -nofriendsui -no-dwrite -nointro -nobigpicture -nofasthtml 
echo -nocrashmonitor -noshaders -no-shared-textures -disablehighdpi -cef-single-process 
echo -cef-in-process-gpu -single_core -cef-disable-d3d11 -cef-disable-sandbox 
echo -disable-winh264 -no-cef-sandbox -vrdisable -cef-disable-breakpad 
echo +open steam://open/minigameslist
echo.
echo [INSTRUCTIONS]
echo 1. Copy the steam_run.bat file to your Steam directory
echo 2. Create a shortcut to this batch file
echo 3. Use this shortcut instead of the regular Steam shortcut
echo.
set /p "confirm=Do you want to continue? (y/n): "
if /i not "%confirm%"=="y" goto :mainMenu

:: Find Steam installation directory
echo.
echo Finding Steam installation directory...
set "STEAM_PATH="
call :getSteamPathFromRegistry
if not defined STEAM_PATH (
    echo [WARNING] Could not detect Steam installation.
    echo.
    call :getManualSteamPath
    if errorlevel 1 goto :applySteamTweaks
)

echo.
echo [INFO] Steam path: !STEAM_PATH!
echo.
echo Copying steam_run.bat to Steam directory...

:: Copy the batch file content to a new file
echo start steam.exe -dev -console -nofriendsui -no-dwrite -nointro -nobigpicture -nofasthtml -nocrashmonitor -noshaders -no-shared-textures -disablehighdpi -cef-single-process -cef-in-process-gpu -single_core -cef-disable-d3d11 -cef-disable-sandbox -disable-winh264 -no-cef-sandbox -vrdisable -cef-disable-breakpad +open steam://open/minigameslist > "%TEMP_DIR%\steam_run.bat"

:: Copy the file to Steam directory
copy /Y "%TEMP_DIR%\steam_run.bat" "!STEAM_PATH!\steam_run.bat" >nul 2>&1
if errorlevel 1 (
    call :showError "Failed to copy file to Steam directory. Check permissions."
    goto :applySteamTweaks
)

echo.
echo [SUCCESS] Steam launch options batch file created at:
echo !STEAM_PATH!\steam_run.bat
echo.
echo [INSTRUCTIONS]
echo 1. Create a shortcut to this batch file on your desktop
echo 2. Use this shortcut instead of the regular Steam shortcut
echo 3. This will launch Steam with optimized settings
echo.
call :pressAnyKey
endlocal
goto :applySteamTweaks

:: ============================================================================
:: FUNCTION: Apply Steam Launch Options (Multi Account)
:: ============================================================================
:applySteamLaunchMulti
setlocal EnableDelayedExpansion
cls
echo ===============================================================================
echo                STEAM LAUNCH OPTIONS (MULTI ACCOUNT)
echo ===============================================================================
echo.
echo This will create a shortcut with optimized Steam launch options for multi-account use:
echo.
echo Launch options:
echo -cef-single-process -cef-disable-gpu -no-dwrite -skipinitialbootstrap 
echo -quicklogin -oldtraymenu -silent -vgui +open steam://open/minigameslist exit
echo.
echo [INSTRUCTIONS]
echo 1. Copy the steam_run.bat file to your Steam directory
echo 2. Create a shortcut to this batch file
echo 3. Use this shortcut instead of the regular Steam shortcut
echo.
set /p "confirm=Do you want to continue? (y/n): "
if /i not "%confirm%"=="y" goto :mainMenu

:: Find Steam installation directory
echo.
echo Finding Steam installation directory...
set "STEAM_PATH="
call :getSteamPathFromRegistry
if not defined STEAM_PATH (
    echo [WARNING] Could not detect Steam installation.
    echo.
    call :getManualSteamPath
    if errorlevel 1 goto :applySteamTweaks
)

echo.
echo [INFO] Steam path: !STEAM_PATH!
echo.
echo Copying steam_run.bat to Steam directory...

:: Copy the batch file content to a new file
echo steam.exe -cef-single-process -cef-disable-gpu -no-dwrite -skipinitialbootstrap -quicklogin -oldtraymenu -silent -vgui +open steam://open/minigameslist exit > "%TEMP_DIR%\steam_run_multi.bat"

:: Copy the file to Steam directory
copy /Y "%TEMP_DIR%\steam_run_multi.bat" "!STEAM_PATH!\steam_run_multi.bat" >nul 2>&1
if errorlevel 1 (
    call :showError "Failed to copy file to Steam directory. Check permissions."
    goto :applySteamTweaks
)

echo.
echo [SUCCESS] Steam multi-account launch options batch file created at:
echo !STEAM_PATH!\steam_run_multi.bat
echo.
echo [INSTRUCTIONS]
echo 1. Create a shortcut to this batch file on your desktop
echo 2. Use this shortcut instead of the regular Steam shortcut
echo 3. This will launch Steam with optimized settings for multi-account use
echo.
call :pressAnyKey
endlocal
goto :applySteamTweaks

:: ============================================================================
:: FUNCTION: Get Manual Steam Path
:: ============================================================================
:getManualSteamPath
echo.
echo Enter the full path to your Steam directory:
echo.
echo Example: C:\Program Files (x86)\Steam
echo.
set /p "STEAM_PATH=Enter path: "

if not defined STEAM_PATH (
    echo [ERROR] No path entered. Operation cancelled.
    exit /b 1
)

:: Remove quotes if present
set "STEAM_PATH=!STEAM_PATH:"=!"

:: Validate Steam path
if not exist "!STEAM_PATH!" (
    echo.
    echo [WARNING] Directory does not exist: !STEAM_PATH!
    set /p "create=Create directory? (y/n): "
    if /i "!create!"=="y" (
        echo Creating directory: !STEAM_PATH!
        mkdir "!STEAM_PATH!" 2>nul
        if errorlevel 1 (
            echo [ERROR] Failed to create directory: !STEAM_PATH!
            echo Please check permissions and try again.
            exit /b 1
        )
        echo [SUCCESS] Directory created: !STEAM_PATH!
    ) else (
        echo Operation cancelled.
        exit /b 1
    )
)

echo [SUCCESS] Steam path set to: !STEAM_PATH!
exit /b 0

:: ============================================================================
:: FUNCTION: Install NoSteamWebHelper
:: ============================================================================
:installNoSteamWebHelper
setlocal EnableDelayedExpansion
cls
echo ===============================================================================
echo                       INSTALL NOSTEAMWEBHELPER
echo ===============================================================================
echo.
echo This tool will install NoSteamWebHelper (by Aetopia) which disables Steam's
echo CEF/Chromium Embedded Framework while games are running.
echo.
echo Benefits:
echo  ? Reduces memory usage while gaming
echo  ? Decreases CPU usage from unnecessary browser components
echo  ? Steam UI still works normally when not gaming
echo.
echo [INSTRUCTIONS]
echo 1. Start Steam
echo 2. NoSteamWebHelper will automatically disable Steam's CEF when games are running
echo 3. You'll see a tray icon that allows you to manually toggle the CEF
echo.
echo [TIP] For best results, add -silent to your Steam shortcut to prevent
echo      the CEF from automatically showing when restored.
echo.
echo [INFO] The tool will download and install umpdc.dll to your Steam directory.
echo.
set /p "confirm=Do you want to continue? (y/n): "
if /i not "%confirm%"=="y" goto :mainMenu


:: Find Steam installation directory
echo.
echo ===============================================================================
echo                       STEAM INSTALLATION DETECTION
echo ===============================================================================
echo.
echo Choose how to specify your Steam installation directory:
echo.
echo   [1] Auto-detect Steam installation (Recommended)
echo   [2] Manually enter Steam path
echo.
set /p "steam_choice=Select option (1-2): "

if "!steam_choice!"=="1" (
    echo.
    echo Attempting auto-detection...
    echo Checking Windows Registry for Steam installation...

    :: Get Steam path
    echo Finding Steam path...
    set "STEAM_PATH="

    :: Try to get Steam path from registry (64-bit)
    for /f "tokens=2*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Valve\Steam" /v InstallPath 2^>nul') do (
        set "STEAM_PATH=%%b"
    )

    :: If not found, try 32-bit registry
    if not defined STEAM_PATH (
        for /f "tokens=2*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\Valve\Steam" /v InstallPath 2^>nul') do (
            set "STEAM_PATH=%%b"
        )
    )

    :: Try current user registry as fallback
    if not defined STEAM_PATH (
        for /f "tokens=2*" %%a in ('reg query "HKEY_CURRENT_USER\SOFTWARE\Valve\Steam" /v SteamPath 2^>nul') do (
            set "STEAM_PATH=%%b"
            :: Replace forward slashes with backslashes if needed
            set "STEAM_PATH=!STEAM_PATH:/=\!"
        )
    )

    if not defined STEAM_PATH (
        echo [WARNING] Auto-detection failed. Falling back to manual entry.
        call :getManualSteamPath
        if errorlevel 1 goto :applySteamTweaks
    )
) else if "!steam_choice!"=="2" (
    echo.
    echo Manual path entry selected.
    call :getManualSteamPath
    if errorlevel 1 goto :applySteamTweaks
) else (
    echo [WARNING] Invalid selection. Defaulting to auto-detection.
    echo.
    echo Attempting auto-detection...
    
    :: Try to get Steam path from registry (64-bit)
    for /f "tokens=2*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Valve\Steam" /v InstallPath 2^>nul') do (
        set "STEAM_PATH=%%b"
    )

    :: If not found, try 32-bit registry
    if not defined STEAM_PATH (
        for /f "tokens=2*" %%a in ('reg query "HKEY_LOCAL_MACHINE\SOFTWARE\Valve\Steam" /v InstallPath 2^>nul') do (
            set "STEAM_PATH=%%b"
        )
    )

    :: Try current user registry as fallback
    if not defined STEAM_PATH (
        for /f "tokens=2*" %%a in ('reg query "HKEY_CURRENT_USER\SOFTWARE\Valve\Steam" /v SteamPath 2^>nul') do (
            set "STEAM_PATH=%%b"
            :: Replace forward slashes with backslashes if needed
            set "STEAM_PATH=!STEAM_PATH:/=\!"
        )
    )

    if not defined STEAM_PATH (
        echo [WARNING] Auto-detection failed. Falling back to manual entry.
        call :getManualSteamPath
        if errorlevel 1 goto :applySteamTweaks
    )
)

echo [SUCCESS] Steam path detected: !STEAM_PATH!
goto :continueNoSteamWebHelper

:continueNoSteamWebHelper
:: Check if Steam is running
tasklist /FI "IMAGENAME eq steam.exe" 2>nul | find /I /N "steam.exe" >nul
if errorlevel 1 goto :startDownloadNoSteamWebHelper

:: Steam is running, so handle it
echo.
echo [WARNING] Steam is currently running.
echo NoSteamWebHelper requires Steam to be closed during installation.
echo.
set /p "close_steam=Would you like to close Steam now? (y/n): "
if /i "!close_steam!"=="y" (
    echo Closing Steam...
    taskkill /F /IM steam.exe >nul 2>&1
    timeout /t 3 >nul
) else (
    echo Please close Steam manually before continuing.
    echo.
    set /p "continue=Press Enter when Steam is closed to continue..."
)

:startDownloadNoSteamWebHelper
:: Download NoSteamWebHelper (umpdc.dll)
echo.
echo ===============================================================================
echo                       DOWNLOADING NOSTEAMWEBHELPER
echo ===============================================================================
echo.
echo Downloading umpdc.dll from Aetopia's GitHub repository...

:: Download file directly with curl
curl -L -o "%TEMP_DIR%\umpdc.dll" "https://github.com/Aetopia/NoSteamWebHelper/releases/latest/download/umpdc.dll"
if errorlevel 1 (
    echo [ERROR] Download failed. Attempting alternate download method...
    
    :: Try using PowerShell as fallback
    powershell -Command "try { [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://github.com/Aetopia/NoSteamWebHelper/releases/latest/download/umpdc.dll' -OutFile '%TEMP_DIR%\umpdc.dll' -UseBasicParsing } catch { exit 1 }"
    
    if errorlevel 1 (
        :: Try using bitsadmin as last resort
        bitsadmin /transfer "NoSteamWebHelperDownload" "https://github.com/Aetopia/NoSteamWebHelper/releases/latest/download/umpdc.dll" "%TEMP_DIR%\umpdc.dll" >nul
        
        if errorlevel 1 (
            call :showError "All download methods failed. Please check your internet connection and try again."
            goto :applySteamTweaks
        )
    )
)

echo.
echo Download successful!
echo Copying file to Steam directory: !STEAM_PATH!\umpdc.dll

:: Copy file to Steam directory with error handling
copy /Y "%TEMP_DIR%\umpdc.dll" "!STEAM_PATH!\umpdc.dll"
if errorlevel 1 (
    echo [WARNING] Failed to copy file. Attempting to run with elevated privileges...
    
    :: Create a temporary elevated script
    echo @echo off > "%TEMP_DIR%\elevate_copy.bat"
    echo copy /Y "%TEMP_DIR%\umpdc.dll" "!STEAM_PATH!\umpdc.dll" >> "%TEMP_DIR%\elevate_copy.bat"
    echo exit >> "%TEMP_DIR%\elevate_copy.bat"
    
    :: Run with elevated privileges
    powershell -Command "Start-Process cmd -ArgumentList '/c %TEMP_DIR%\elevate_copy.bat' -Verb RunAs"
    timeout /t 3 >nul
    
    :: Check if file was copied
    if not exist "!STEAM_PATH!\umpdc.dll" (
        call :showError "Failed to copy file to Steam directory. Please try running the script as administrator."
        goto :applySteamTweaks
    )
)

echo [SUCCESS] NoSteamWebHelper has been installed to: !STEAM_PATH!\umpdc.dll
echo.
echo [INSTRUCTIONS]
echo 1. Start Steam
echo 2. NoSteamWebHelper will automatically disable Steam's CEF when games are running
echo 3. You'll see a tray icon that allows you to manually toggle the CEF

call :pressAnyKey
endlocal
goto :applySteamTweaks

:: ============================================================================
:: EXIT SCRIPT
:: ============================================================================
:exitScript
cls
echo.
echo ===============================================================================
echo  [SUCCESS] CS2 Utility v%SCRIPT_VERSION% completed successfully
echo  All operations finished at %time% on %date%
echo  https://www.github.com/er1nz
echo ===============================================================================
echo.
echo Cleaning up temporary files...
if exist "%TEMP_DIR%" rmdir /s /q "%TEMP_DIR%" >nul 2>&1

timeout /t 3 >nul
exit /b 0

:: ============================================================================
:: UTILITY FUNCTIONS
:: ============================================================================

:getCS2Directory
:: Parameters: %1=file type, %2=subdirectory, %3=return variable name
echo Enter the full path to your CS2 directory where you want to place the %~1 file.
echo.
echo Example path structure:
echo   Steam\steamapps\common\Counter-Strike Global Offensive\%~2
echo.
echo Common Steam locations:
echo   C:\Program Files (x86)\Steam\steamapps\common\Counter-Strike Global Offensive\%~2
echo   C:\Steam\steamapps\common\Counter-Strike Global Offensive\%~2
echo.
set /p "dest=Enter destination path: "

:: Validate input
if not defined dest (
    call :showError "No path entered. Operation cancelled."
    exit /b 1
)

:: Remove quotes if present
set "dest=%dest:"=%"

:: Check if directory exists
if not exist "%dest%" (
    echo.
    echo [WARNING] Directory does not exist: %dest%
    set /p "create=Create directory? (y/n): "
    if /i "%create%"=="y" (
        mkdir "%dest%" >nul 2>&1
        if errorlevel 1 (
            call :showError "Failed to create directory: %dest%"
            exit /b 1
        )
        echo [SUCCESS] Directory created: %dest%
    ) else (
        echo Operation cancelled.
        exit /b 1
    )
)

:: Set the return variable
set "%~3=%dest%"
exit /b 0

:downloadFile
:: Parameters: %1=URL, %2=filename, %3=destination directory
setlocal
set "url=%~1"
set "filename=%~2"
set "destdir=%~3"
set "tempfile=%TEMP_DIR%\%filename%"

echo Downloading from: %url%
echo Temporary file: %tempfile%

powershell -Command "try { [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%url%' -OutFile '%tempfile%' -UseBasicParsing } catch { exit 1 }"
if errorlevel 1 (
    call :showError "Failed to download %filename%. Please check your internet connection."
    exit /b 1
)

if not exist "%tempfile%" (
    call :showError "Download failed - file not found: %tempfile%"
    exit /b 1
)

echo Moving file to destination...
move /Y "%tempfile%" "%destdir%\%filename%" >nul 2>&1
if errorlevel 1 (
    call :showError "Failed to move %filename% to %destdir%"
    exit /b 1
)

echo [SUCCESS] %filename% downloaded and installed successfully.
exit /b 0

:showError
echo.
echo [ERROR] %~1
echo.
timeout /t 3 >nul
exit /b 0

:pressAnyKey
echo.
echo Press any key to continue...
pause >nul
exit /b 0

:: ============================================================================
:: FUNCTION: Configure Launch Parameters
:LaunchSettings
cls
echo ===============================================================================
echo                         CONFIGURE LAUNCH PARAMETERS
echo ===============================================================================
echo.
echo Recommended launch options for CS2:
echo.
echo +fps_max 999 -exec autoexec -vprof_off -iv_off
echo.
echo [INFO] Copying launch options to clipboard...
echo +fps_max 999 -exec autoexec -vprof_off -iv_off | clip
echo.
echo [SUCCESS] Launch options copied to clipboard.
echo.
echo [INSTRUCTIONS]
echo 1. Open Steam Library
echo 2. Right-click on Counter-Strike 2
echo 3. Select "Properties"
echo 4. In the "Launch Options" field, paste the copied parameters
echo 5. Close the Properties window
echo.
call :pressAnyKey
goto :mainMenu


::DMPS1:<#
::DMPS1:    USB / PCIe / Network Optimizer by malisharik80 (t.me/malisharik80)
::DMPS1:
::DMPS1:    Features:
::DMPS1:      - disables unused USB hubs and empty PCIe root ports;
::DMPS1:      - disables power saving on active USB ports (selective suspend,
::DMPS1:        USB 3 LPM, PCIe ASPM, and device power-management checkboxes);
::DMPS1:      - disables network adapter power-saving options such as EEE,
::DMPS1:        Green Ethernet, Power Saving Mode, Gigabit Lite, and Ultra Low Power;
::DMPS1:      - adjusts HPET and dynamic tick settings;
::DMPS1:      - saves changes so they can be reverted from the Restore menu.
::DMPS1:
::DMPS1:    Run as administrator. The script requests elevation when needed.
::DMPS1:
::DMPS1:    Optional modes:
::DMPS1:      -Mode Scan | Usb | Pcie | PortPower | Net | Timer | All | Restore
::DMPS1:#>
::DMPS1:param(
::DMPS1:    [ValidateSet('Menu', 'Scan', 'Usb', 'Pcie', 'PortPower', 'Net', 'Timer', 'All', 'Restore')]
::DMPS1:    [string]$Mode = 'Menu'
::DMPS1:)
::DMPS1:
::DMPS1:# Keep the console open and show errors
::DMPS1:trap {
::DMPS1:    Write-Host ''
::DMPS1:    Write-Host "ERROR: $($_.Exception.Message)" -ForegroundColor Red
::DMPS1:    Write-Host "Line: $($_.InvocationInfo.ScriptLineNumber)" -ForegroundColor DarkGray
::DMPS1:    Read-Host 'Press Enter to exit' | Out-Null
::DMPS1:    exit 1
::DMPS1:}
::DMPS1:
::DMPS1:
::DMPS1:# ================== Автозапуск от администратора ==================
::DMPS1:$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
::DMPS1:if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
::DMPS1:    if (-not $PSCommandPath) {
::DMPS1:        Write-Host 'Save the script as a .ps1 file and run it again.' -ForegroundColor Red
::DMPS1:        Read-Host 'Press Enter to exit' | Out-Null
::DMPS1:        exit 1
::DMPS1:    }
::DMPS1:    $psExe    = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
::DMPS1:    $argsLine = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Mode $Mode"
::DMPS1:    try {
::DMPS1:        Start-Process -FilePath $psExe -ArgumentList $argsLine -Verb RunAs
::DMPS1:    } catch {
::DMPS1:        Write-Host 'Could not obtain administrator privileges (the UAC prompt was declined).' -ForegroundColor Red
::DMPS1:        Start-Sleep -Seconds 3
::DMPS1:    }
::DMPS1:    exit
::DMPS1:}
::DMPS1:
::DMPS1:if (-not (Get-Command Get-PnpDevice -ErrorAction SilentlyContinue)) {
::DMPS1:    Write-Host 'The PnpDevice module was not found. Windows 10 or 11 is required.' -ForegroundColor Red
::DMPS1:    Read-Host 'Press Enter to exit' | Out-Null
::DMPS1:    exit 1
::DMPS1:}
::DMPS1:
::DMPS1:# ================== Настройки ==================
::DMPS1:$BackupDir   = Join-Path $env:ProgramData 'malisharik80'
::DMPS1:$BackupFile  = Join-Path $BackupDir 'disabled-devices.json'
::DMPS1:$HubServices = @('USBHUB3', 'usbhub', 'USBHUB')
::DMPS1:$PciDeviceTypeKey = '{3AB22E31-8264-4B4E-9AF5-A8D2D8E33E62} 1'   # DEVPKEY_PciDevice_DeviceType
::DMPS1:$PciRootPortType  = 8                                            # PCI Express Root Port
::DMPS1:
::DMPS1:# Power plan values: 0 = power saving disabled
::DMPS1:$PowerTweaks = @(
::DMPS1:    @{ Sub = '2a737441-1930-4402-8d77-b2bebba308a3'; Setting = '48e6b7a6-50f5-4782-a5d4-53bb8f07e226'; Name = 'USB: Selective Suspend'; Value = 0 },
::DMPS1:    @{ Sub = '2a737441-1930-4402-8d77-b2bebba308a3'; Setting = 'd4e98f31-5ffe-4ce1-be31-1b38b384c009'; Name = 'USB 3: Link Power Management'; Value = 0 },
::DMPS1:    @{ Sub = '501a4d13-42af-4429-9fd1-a8218c268e20'; Setting = 'ee12f906-d277-404b-b6da-e5fa1a576df5'; Name = 'PCI Express: Link State Power Management (ASPM)'; Value = 0 }
::DMPS1:)
::DMPS1:
::DMPS1:# USB device registry settings (Device Parameters)
::DMPS1:$UsbRegValues = @('EnhancedPowerManagementEnabled', 'AllowIdleIrpInD3', 'SelectiveSuspendEnabled')
::DMPS1:
::DMPS1:# Network power-saving settings (Intel, Realtek, Killer, and others)
::DMPS1:$NetKeywords = @(
::DMPS1:    '*EEE', 'EEE', 'EEELinkAdvertisement', 'AdvancedEEE', 'EnableGreenEthernet', 'GreenEthernet',
::DMPS1:    'GigaLite', 'PowerSavingMode', '*SelectiveSuspend', '*DeviceSleepOnDisconnect', 'ULPMode',
::DMPS1:    'SipsEnabled', 'ReduceSpeedOnPowerDown', 'AutoPowerSaveModeEnabled', 'EnableDynamicPowerGating',
::DMPS1:    'EnableConnectedPowerGating', 'EnableSavePowerNow', 'AutoDisableGigabit'
::DMPS1:)
::DMPS1:$NetNamePattern = 'Energy.?Efficient|EEE|Green|Power Sav|Gigabit Lite|GigaLite|Ultra Low Power|Idle Power|Power Down|Power Gating|Selective Suspend|Sleep on Disconnect|battery saver|Auto Disable Gigabit|Энергосбер|Энергоэфф|Экономи'
::DMPS1:$NetSkipPattern = 'Wake|WOL|Пробужд'
::DMPS1:$OffPattern     = '^(Disabled?|Off|Выкл\w*\.?|Откл\w*\.?)$'
::DMPS1:
::DMPS1:$StateKeys = @('Devices', 'Registry', 'WmiPower', 'NetAdv', 'PowerCfg', 'Bcd')
::DMPS1:$script:RestorePointDone = $false
::DMPS1:$script:NeedReboot       = $false
::DMPS1:
::DMPS1:# ================== Оформление ==================
::DMPS1:function Show-Banner {
::DMPS1:    Clear-Host
::DMPS1:    Write-Host '=======================================================================' -ForegroundColor DarkCyan
::DMPS1:    Write-Host '   USB / PCIe / Network Optimizer by malisharik80 (t.me/malisharik80)' -ForegroundColor Cyan
::DMPS1:    Write-Host '=======================================================================' -ForegroundColor DarkCyan
::DMPS1:    Write-Host ''
::DMPS1:}
::DMPS1:
::DMPS1:function Confirm-Action([string]$Text) {
::DMPS1:    $answer = Read-Host "$Text [y/N]"
::DMPS1:    return ($answer -match '^(y|yes|д|да)$')
::DMPS1:}
::DMPS1:
::DMPS1:function Show-List($Devices, [string]$Title) {
::DMPS1:    Write-Host $Title -ForegroundColor Cyan
::DMPS1:    if (-not $Devices -or @($Devices).Count -eq 0) {
::DMPS1:        Write-Host '  — No devices found' -ForegroundColor DarkGray
::DMPS1:        return
::DMPS1:    }
::DMPS1:    foreach ($d in $Devices) {
::DMPS1:        Write-Host "  • $($d.FriendlyName)"
::DMPS1:        Write-Host "    $($d.InstanceId)" -ForegroundColor DarkGray
::DMPS1:    }
::DMPS1:}
::DMPS1:
::DMPS1:function Test-IsLaptop {
::DMPS1:    return [bool](Get-CimInstance -ClassName Win32_Battery -ErrorAction SilentlyContinue)
::DMPS1:}
::DMPS1:
::DMPS1:# ================== Бэкап для отката ==================
::DMPS1:function New-State {
::DMPS1:    $o = [ordered]@{}
::DMPS1:    foreach ($k in $StateKeys) { $o[$k] = @() }
::DMPS1:    return [pscustomobject]$o
::DMPS1:}
::DMPS1:
::DMPS1:function Read-State {
::DMPS1:    $s = New-State
::DMPS1:    if (Test-Path -LiteralPath $BackupFile) {
::DMPS1:        try {
::DMPS1:            $raw = Get-Content -LiteralPath $BackupFile -Raw -Encoding UTF8
::DMPS1:            if (-not [string]::IsNullOrWhiteSpace($raw)) {
::DMPS1:                $data = ConvertFrom-Json -InputObject $raw
::DMPS1:                if ($data -is [array]) {
::DMPS1:                    $s.Devices = @($data)   # файл от старой версии скрипта
::DMPS1:                } else {
::DMPS1:                    foreach ($k in $StateKeys) {
::DMPS1:                        if ($data.PSObject.Properties[$k]) { $s.$k = @($data.$k | Where-Object { $_ }) }
::DMPS1:                    }
::DMPS1:                }
::DMPS1:            }
::DMPS1:        } catch {
::DMPS1:            Write-Host "Could not read the restore data: $($_.Exception.Message)" -ForegroundColor Yellow
::DMPS1:        }
::DMPS1:    }
::DMPS1:    foreach ($d in $s.Devices) {
::DMPS1:        if (-not $d.PSObject.Properties['Key']) { $d | Add-Member -NotePropertyName Key -NotePropertyValue $d.InstanceId }
::DMPS1:    }
::DMPS1:    return $s
::DMPS1:}
::DMPS1:
::DMPS1:function Save-State {
::DMPS1:    $empty = $true
::DMPS1:    foreach ($k in $StateKeys) { if (@($script:State.$k).Count -gt 0) { $empty = $false } }
::DMPS1:    if ($empty) {
::DMPS1:        Remove-Item -LiteralPath $BackupFile -Force -ErrorAction SilentlyContinue
::DMPS1:        return
::DMPS1:    }
::DMPS1:    if (-not (Test-Path -LiteralPath $BackupDir)) { New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null }
::DMPS1:    ConvertTo-Json -InputObject $script:State -Depth 5 | Set-Content -LiteralPath $BackupFile -Encoding UTF8
::DMPS1:}
::DMPS1:
::DMPS1:# Запоминаем только ПЕРВОЕ (исходное) значение — повторный запуск не затрёт оригинал
::DMPS1:function Add-StateItem([string]$Section, [string]$Key, [hashtable]$Data) {
::DMPS1:    if (@($script:State.$Section | Where-Object { $_.Key -eq $Key }).Count -gt 0) { return $false }
::DMPS1:    $Data['Key'] = $Key
::DMPS1:    $script:State.$Section = @($script:State.$Section) + [pscustomobject]$Data
::DMPS1:    Save-State
::DMPS1:    return $true
::DMPS1:}
::DMPS1:
::DMPS1:function Remove-StateItem([string]$Section, [string]$Key) {
::DMPS1:    $script:State.$Section = @($script:State.$Section | Where-Object { $_.Key -ne $Key })
::DMPS1:    Save-State
::DMPS1:}
::DMPS1:
::DMPS1:function New-RestorePointSafe {
::DMPS1:    if ($script:RestorePointDone) { return }
::DMPS1:    $script:RestorePointDone = $true
::DMPS1:    Write-Host 'Creating a system restore point...' -ForegroundColor Cyan
::DMPS1:    try {
::DMPS1:        Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
::DMPS1:        Checkpoint-Computer -Description 'malisharik80 Optimizer' -RestorePointType MODIFY_SETTINGS -ErrorAction Stop
::DMPS1:        Write-Host 'System restore point created.' -ForegroundColor Green
::DMPS1:    } catch {
::DMPS1:        Write-Host "Could not create a restore point: $($_.Exception.Message)" -ForegroundColor Yellow
::DMPS1:        Write-Host 'You can still revert changes using “Restore”.' -ForegroundColor Yellow
::DMPS1:    }
::DMPS1:    Write-Host ''
::DMPS1:}
::DMPS1:
::DMPS1:# ================== Устройства ==================
::DMPS1:function Get-DevProp([string]$Id, [string]$Key) {
::DMPS1:    try { (Get-PnpDeviceProperty -InstanceId $Id -KeyName $Key -ErrorAction Stop).Data } catch { $null }
::DMPS1:}
::DMPS1:
::DMPS1:function Get-PresentChildren([string]$Id) {
::DMPS1:    $kids = Get-DevProp $Id 'DEVPKEY_Device_Children'
::DMPS1:    if (-not $kids) { return }
::DMPS1:    foreach ($k in @($kids)) {
::DMPS1:        $dev = Get-PnpDevice -InstanceId $k -ErrorAction SilentlyContinue
::DMPS1:        if ($dev -and $dev.Present) { $dev }
::DMPS1:    }
::DMPS1:}
::DMPS1:
::DMPS1:function Test-IsUsbHub([string]$Id) {
::DMPS1:    $svc = Get-DevProp $Id 'DEVPKEY_Device_Service'
::DMPS1:    return [bool]($svc -and ($HubServices -contains $svc))
::DMPS1:}
::DMPS1:
::DMPS1:function Test-HubInUse([string]$Id, [int]$Depth = 0) {
::DMPS1:    if ($Depth -gt 8) { return $true }
::DMPS1:    foreach ($child in @(Get-PresentChildren $Id)) {
::DMPS1:        if (Test-IsUsbHub $child.InstanceId) {
::DMPS1:            if (Test-HubInUse $child.InstanceId ($Depth + 1)) { return $true }
::DMPS1:        } else {
::DMPS1:            return $true
::DMPS1:        }
::DMPS1:    }
::DMPS1:    return $false
::DMPS1:}
::DMPS1:
::DMPS1:function Get-UnusedUsbHubs {
::DMPS1:    $hubs = @(Get-PnpDevice -Class USB -PresentOnly -ErrorAction SilentlyContinue |
::DMPS1:        Where-Object { $_.Status -eq 'OK' -and (Test-IsUsbHub $_.InstanceId) })
::DMPS1:    $unused = @(foreach ($h in $hubs) { if (-not (Test-HubInUse $h.InstanceId)) { $h } })
::DMPS1:    if ($unused.Count -eq 0) { return }
::DMPS1:    $ids = @($unused | ForEach-Object { $_.InstanceId })
::DMPS1:    $unused | Where-Object { $ids -notcontains (Get-DevProp $_.InstanceId 'DEVPKEY_Device_Parent') }
::DMPS1:}
::DMPS1:
::DMPS1:function Test-IsRootPort($Dev) {
::DMPS1:    if ($Dev.InstanceId -notlike 'PCI\*') { return $false }
::DMPS1:    $type = Get-DevProp $Dev.InstanceId $PciDeviceTypeKey
::DMPS1:    if ($null -ne $type) { return ([int]$type -eq $PciRootPortType) }
::DMPS1:    return ($Dev.FriendlyName -match 'Root Port|Корневой порт')
::DMPS1:}
::DMPS1:
::DMPS1:function Get-UnusedRootPorts {
::DMPS1:    Get-PnpDevice -Class System -PresentOnly -ErrorAction SilentlyContinue |
::DMPS1:        Where-Object {
::DMPS1:            $_.Status -eq 'OK' -and
::DMPS1:            (Test-IsRootPort $_) -and
::DMPS1:            (@(Get-PresentChildren $_.InstanceId).Count -eq 0)
::DMPS1:        }
::DMPS1:}
::DMPS1:
::DMPS1:function Get-HpetDevice {
::DMPS1:    Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'ACPI\PNP0103\*' }
::DMPS1:}
::DMPS1:
::DMPS1:function Disable-Devices($Devices, [string]$Kind) {
::DMPS1:    New-RestorePointSafe
::DMPS1:    $ok = 0
::DMPS1:    foreach ($d in $Devices) {
::DMPS1:        $added = $false
::DMPS1:        try {
::DMPS1:            $added = Add-StateItem 'Devices' $d.InstanceId @{
::DMPS1:                InstanceId = $d.InstanceId; FriendlyName = $d.FriendlyName; Kind = $Kind; Date = (Get-Date).ToString('s')
::DMPS1:            }
::DMPS1:            Disable-PnpDevice -InstanceId $d.InstanceId -Confirm:$false -ErrorAction Stop
::DMPS1:            Write-Host "  [OFF] $($d.FriendlyName)" -ForegroundColor Green
::DMPS1:            $ok++
::DMPS1:        } catch {
::DMPS1:            Write-Host "  [ERROR] $($d.FriendlyName): $($_.Exception.Message)" -ForegroundColor Red
::DMPS1:            if ($added) { Remove-StateItem 'Devices' $d.InstanceId }
::DMPS1:        }
::DMPS1:    }
::DMPS1:    return $ok
::DMPS1:}
::DMPS1:
::DMPS1:# ================== Реестр ==================
::DMPS1:function Set-RegZero([string]$Path, [string]$Name) {
::DMPS1:    try {
::DMPS1:        if (-not (Test-Path -LiteralPath $Path)) { return $false }
::DMPS1:        $item    = Get-Item -LiteralPath $Path
::DMPS1:        $existed = $item.GetValueNames() -contains $Name
::DMPS1:        $kind    = 'DWord'
::DMPS1:        $saved   = $null
::DMPS1:        if ($existed) {
::DMPS1:            $kind = $item.GetValueKind($Name).ToString()
::DMPS1:            $old  = $item.GetValue($Name)
::DMPS1:            if ($kind -eq 'DWord') {
::DMPS1:                if ([int]$old -eq 0) { return $false }
::DMPS1:                $saved = [int]$old
::DMPS1:            } elseif ($kind -eq 'Binary') {
::DMPS1:                if (@($old | Where-Object { $_ -ne 0 }).Count -eq 0) { return $false }
::DMPS1:                $saved = [Convert]::ToBase64String([byte[]]$old)
::DMPS1:            } else {
::DMPS1:                return $false   # незнакомый тип — не трогаем
::DMPS1:            }
::DMPS1:        }
::DMPS1:        $added = Add-StateItem 'Registry' "$Path|$Name" @{ Path = $Path; Name = $Name; Existed = $existed; Kind = $kind; Value = $saved }
::DMPS1:        try {
::DMPS1:            if ($kind -eq 'Binary') {
::DMPS1:                New-ItemProperty -LiteralPath $Path -Name $Name -PropertyType Binary -Value ([byte[]]@(0)) -Force -ErrorAction Stop | Out-Null
::DMPS1:            } else {
::DMPS1:                New-ItemProperty -LiteralPath $Path -Name $Name -PropertyType DWord -Value 0 -Force -ErrorAction Stop | Out-Null
::DMPS1:            }
::DMPS1:        } catch {
::DMPS1:            if ($added) { Remove-StateItem 'Registry' "$Path|$Name" }
::DMPS1:            return $false
::DMPS1:        }
::DMPS1:        return $true
::DMPS1:    } catch {
::DMPS1:        return $false
::DMPS1:    }
::DMPS1:}
::DMPS1:
::DMPS1:# ================== «Разрешить отключение этого устройства для экономии энергии» ==================
::DMPS1:function Disable-WmiPower([string[]]$Prefixes) {
::DMPS1:    $count = 0
::DMPS1:    $items = @(Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue)
::DMPS1:    foreach ($inst in $items) {
::DMPS1:        if (-not $inst.Enable) { continue }
::DMPS1:        $match = $false
::DMPS1:        foreach ($p in $Prefixes) {
::DMPS1:            if ($p -and $inst.InstanceName.StartsWith($p, [StringComparison]::OrdinalIgnoreCase)) { $match = $true; break }
::DMPS1:        }
::DMPS1:        if (-not $match) { continue }
::DMPS1:        $added = Add-StateItem 'WmiPower' $inst.InstanceName @{ InstanceName = $inst.InstanceName; Enable = $true }
::DMPS1:        try {
::DMPS1:            Set-CimInstance -InputObject $inst -Property @{ Enable = $false } -ErrorAction Stop
::DMPS1:            $count++
::DMPS1:        } catch {
::DMPS1:            if ($added) { Remove-StateItem 'WmiPower' $inst.InstanceName }
::DMPS1:        }
::DMPS1:    }
::DMPS1:    return $count
::DMPS1:}
::DMPS1:
::DMPS1:# ================== План питания ==================
::DMPS1:function Get-ActiveSchemeGuid {
::DMPS1:    $o = powercfg /getactivescheme
::DMPS1:    if ("$o" -match '([0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12})') { return $Matches[1] }
::DMPS1:    return 'SCHEME_CURRENT'
::DMPS1:}
::DMPS1:
::DMPS1:function Get-PowerCfgValue([string]$Scheme, [string]$Sub, [string]$Setting) {
::DMPS1:    $out = powercfg /query $Scheme $Sub $Setting 2>$null
::DMPS1:    if ($LASTEXITCODE -ne 0 -or -not $out) { return $null }
::DMPS1:    $vals = @([regex]::Matches(($out -join "`n"), ':\s*0x([0-9a-fA-F]+)') |
::DMPS1:        ForEach-Object { [Convert]::ToInt32($_.Groups[1].Value, 16) })
::DMPS1:    if ($vals.Count -lt 2) { return $null }
::DMPS1:    return [pscustomobject]@{ AC = $vals[-2]; DC = $vals[-1] }
::DMPS1:}
::DMPS1:
::DMPS1:function Set-PowerTweak([string]$Scheme, $T) {
::DMPS1:    $cur = Get-PowerCfgValue $Scheme $T.Sub $T.Setting
::DMPS1:    if (-not $cur) { Write-Host "  [—] $($T.Name): unavailable on this system" -ForegroundColor DarkGray; return }
::DMPS1:    if ($cur.AC -eq $T.Value -and $cur.DC -eq $T.Value) { Write-Host "  [OK] $($T.Name): already disabled" -ForegroundColor DarkGray; return }
::DMPS1:    Add-StateItem 'PowerCfg' "$Scheme|$($T.Sub)|$($T.Setting)" @{
::DMPS1:        Scheme = $Scheme; Sub = $T.Sub; Setting = $T.Setting; Name = $T.Name; AC = $cur.AC; DC = $cur.DC
::DMPS1:    } | Out-Null
::DMPS1:    powercfg /setacvalueindex $Scheme $T.Sub $T.Setting $T.Value | Out-Null
::DMPS1:    powercfg /setdcvalueindex $Scheme $T.Sub $T.Setting $T.Value | Out-Null
::DMPS1:    Write-Host "  [OFF] $($T.Name)" -ForegroundColor Green
::DMPS1:}
::DMPS1:
::DMPS1:# ================== BCD (параметры загрузки) ==================
::DMPS1:function Get-BcdValue([string]$Name) {
::DMPS1:    $out = bcdedit /enum '{current}' 2>$null
::DMPS1:    foreach ($line in $out) {
::DMPS1:        if ($line -match "^\s*$Name\s+(\S+)") { return $Matches[1] }
::DMPS1:    }
::DMPS1:    return $null
::DMPS1:}
::DMPS1:
::DMPS1:function Set-BcdTweak([string]$Name, [string]$Value) {
::DMPS1:    # $Value пустой = удалить параметр
::DMPS1:    $cur = Get-BcdValue $Name
::DMPS1:    if (-not $Value) {
::DMPS1:        if ($null -eq $cur) { Write-Host "  [OK] $Name not set" -ForegroundColor DarkGray; return }
::DMPS1:    } elseif ($cur -match '^(Yes|Да|On|True)$') {
::DMPS1:        Write-Host "  [OK] $Name is already set to $Value" -ForegroundColor DarkGray; return
::DMPS1:    }
::DMPS1:    $added = Add-StateItem 'Bcd' $Name @{ Name = $Name; Existed = ($null -ne $cur); Value = $cur }
::DMPS1:    if (-not $Value) { bcdedit /deletevalue '{current}' $Name | Out-Null }
::DMPS1:    else             { bcdedit /set '{current}' $Name $Value | Out-Null }
::DMPS1:    if ($LASTEXITCODE -ne 0) {
::DMPS1:        Write-Host "  [ERROR] bcdedit $Name" -ForegroundColor Red
::DMPS1:        if ($added) { Remove-StateItem 'Bcd' $Name }
::DMPS1:        return
::DMPS1:    }
::DMPS1:    if (-not $Value) { Write-Host "  [OFF] $Name removed" -ForegroundColor Green }
::DMPS1:    else             { Write-Host "  [SET] $Name = $Value" -ForegroundColor Green }
::DMPS1:    $script:NeedReboot = $true
::DMPS1:}
::DMPS1:
::DMPS1:function Confirm-BitLocker {
::DMPS1:    try {
::DMPS1:        $bl = Get-BitLockerVolume -MountPoint $env:SystemDrive -ErrorAction Stop
::DMPS1:        if ("$($bl.ProtectionStatus)" -eq 'On') {
::DMPS1:            Write-Host 'BitLocker is enabled on the system drive. After changing boot settings,' -ForegroundColor Yellow
::DMPS1:            Write-Host 'Windows may ask for the recovery key.' -ForegroundColor Yellow
::DMPS1:            if (Confirm-Action 'Suspend BitLocker until the next reboot?') {
::DMPS1:                Suspend-BitLocker -MountPoint $env:SystemDrive -RebootCount 1 | Out-Null
::DMPS1:                Write-Host 'BitLocker was suspended for one reboot.' -ForegroundColor Green
::DMPS1:            }
::DMPS1:        }
::DMPS1:    } catch { }
::DMPS1:}
::DMPS1:
::DMPS1:# ================== Сеть ==================
::DMPS1:function Get-NetPowerProps {
::DMPS1:    foreach ($a in @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue)) {
::DMPS1:        foreach ($p in @(Get-NetAdapterAdvancedProperty -Name $a.Name -ErrorAction SilentlyContinue)) {
::DMPS1:            $kw = $p.RegistryKeyword
::DMPS1:            $dn = "$($p.DisplayName)"
::DMPS1:            if (-not $kw) { continue }
::DMPS1:            if ($dn -match $NetSkipPattern) { continue }
::DMPS1:            if (-not (($NetKeywords -contains $kw) -or ($dn -match $NetNamePattern))) { continue }
::DMPS1:
::DMPS1:            $dvals = @($p.ValidDisplayValues)
::DMPS1:            $rvals = @($p.ValidRegistryValues)
::DMPS1:            $target = $null
::DMPS1:            for ($i = 0; $i -lt $dvals.Count; $i++) {
::DMPS1:                if ("$($dvals[$i])" -match $OffPattern -and $i -lt $rvals.Count) { $target = "$($rvals[$i])"; break }
::DMPS1:            }
::DMPS1:            if ($null -eq $target -and $rvals -contains '0') { $target = '0' }
::DMPS1:            if ($null -eq $target) { continue }
::DMPS1:
::DMPS1:            $cur = "$(@($p.RegistryValue)[0])"
::DMPS1:            if ($cur -eq $target) { continue }
::DMPS1:            [pscustomobject]@{
::DMPS1:                Adapter = $a.Name; Keyword = $kw; DisplayName = $dn
::DMPS1:                Current = $cur; CurrentDisplay = "$($p.DisplayValue)"; Target = $target
::DMPS1:            }
::DMPS1:        }
::DMPS1:    }
::DMPS1:}
::DMPS1:
::DMPS1:# ================== Режимы ==================
::DMPS1:function Invoke-Usb {
::DMPS1:    $list = @(Get-UnusedUsbHubs)
::DMPS1:    Show-List $list 'Unused USB hubs (nothing is currently connected to them):'
::DMPS1:    if ($list.Count -eq 0) { return }
::DMPS1:    Write-Host ''
::DMPS1:    Write-Host 'Devices later connected to these ports will not work until you restore the changes.' -ForegroundColor Yellow
::DMPS1:    if (-not (Confirm-Action 'Disable them?')) { return }
::DMPS1:    $n = Disable-Devices $list 'USB'
::DMPS1:    Write-Host "USB hubs disabled: $n" -ForegroundColor Green
::DMPS1:}
::DMPS1:
::DMPS1:function Invoke-Pcie {
::DMPS1:    $list = @(Get-UnusedRootPorts)
::DMPS1:    Show-List $list 'Empty PCIe root ports (nothing is connected to them):'
::DMPS1:    if ($list.Count -eq 0) { return }
::DMPS1:    Write-Host ''
::DMPS1:    Write-Host 'WARNING: a disabled port will not detect devices you install later' -ForegroundColor Yellow
::DMPS1:    Write-Host 'in this PCIe / M.2 slot, or Thunderbolt and hot-plug devices.' -ForegroundColor Yellow
::DMPS1:    if (-not (Confirm-Action 'Disable them?')) { return }
::DMPS1:    $n = Disable-Devices $list 'PCIe'
::DMPS1:    Write-Host "PCIe root ports disabled: $n" -ForegroundColor Green
::DMPS1:    if ($n -gt 0) { $script:NeedReboot = $true }
::DMPS1:}
::DMPS1:
::DMPS1:function Invoke-PortPower {
::DMPS1:    Write-Host 'Power saving on active ports:' -ForegroundColor Cyan
::DMPS1:    Write-Host '  • Power plan: USB selective suspend, USB 3 LPM, PCIe ASPM'
::DMPS1:    Write-Host '  • USB and HID (mouse, keyboard) “Allow the computer to turn off this device” option'
::DMPS1:    Write-Host '  • USB device registry: EnhancedPowerManagement, AllowIdleIrpInD3, SelectiveSuspend'
::DMPS1:    if (Test-IsLaptop) {
::DMPS1:        Write-Host ''
::DMPS1:        Write-Host 'This appears to be a laptop; battery life may decrease.' -ForegroundColor Yellow
::DMPS1:    }
::DMPS1:    if (-not (Confirm-Action 'Turn off power saving?')) { return }
::DMPS1:    New-RestorePointSafe
::DMPS1:
::DMPS1:    $scheme = Get-ActiveSchemeGuid
::DMPS1:    foreach ($t in $PowerTweaks) { Set-PowerTweak $scheme $t }
::DMPS1:    powercfg /setactive $scheme | Out-Null
::DMPS1:
::DMPS1:    $w = Disable-WmiPower @('USB\', 'HID\')
::DMPS1:    Write-Host "  [OFF] “Allow the computer to turn off this device to save power” disabled for devices: $w" -ForegroundColor Green
::DMPS1:
::DMPS1:    $r = 0
::DMPS1:    $usbDevs = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue |
::DMPS1:        Where-Object { $_.InstanceId -like 'USB\*' -and $_.Status -eq 'OK' })
::DMPS1:    foreach ($d in $usbDevs) {
::DMPS1:        $path = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($d.InstanceId)\Device Parameters"
::DMPS1:        foreach ($name in $UsbRegValues) { if (Set-RegZero $path $name) { $r++ } }
::DMPS1:    }
::DMPS1:    Write-Host "  [OFF] USB registry settings changed: $r" -ForegroundColor Green
::DMPS1:    $script:NeedReboot = $true
::DMPS1:}
::DMPS1:
::DMPS1:function Invoke-Net {
::DMPS1:    $list = @(Get-NetPowerProps)
::DMPS1:    Write-Host 'Network adapter power saving:' -ForegroundColor Cyan
::DMPS1:    if ($list.Count -eq 0) {
::DMPS1:        Write-Host '  — already disabled or unsupported by the adapter' -ForegroundColor DarkGray
::DMPS1:    } else {
::DMPS1:        foreach ($x in $list) { Write-Host "  • [$($x.Adapter)] $($x.DisplayName): $($x.CurrentDisplay)" }
::DMPS1:    }
::DMPS1:    Write-Host '  • “Allow the computer to turn off this device to save power” option'
::DMPS1:    Write-Host ''
::DMPS1:    Write-Host 'Internet access will be interrupted briefly while the adapter restarts.' -ForegroundColor Yellow
::DMPS1:    if (-not (Confirm-Action 'Turn off power saving?')) { return }
::DMPS1:    New-RestorePointSafe
::DMPS1:
::DMPS1:    $touched = @()
::DMPS1:    foreach ($x in $list) {
::DMPS1:        $key = "$($x.Adapter)|$($x.Keyword)"
::DMPS1:        $added = Add-StateItem 'NetAdv' $key @{ Adapter = $x.Adapter; Keyword = $x.Keyword; DisplayName = $x.DisplayName; Value = $x.Current }
::DMPS1:        try {
::DMPS1:            Set-NetAdapterAdvancedProperty -Name $x.Adapter -RegistryKeyword $x.Keyword -RegistryValue $x.Target -NoRestart -ErrorAction Stop
::DMPS1:            Write-Host "  [OFF] [$($x.Adapter)] $($x.DisplayName)" -ForegroundColor Green
::DMPS1:            $touched += $x.Adapter
::DMPS1:        } catch {
::DMPS1:            Write-Host "  [ERROR] [$($x.Adapter)] $($x.DisplayName): $($_.Exception.Message)" -ForegroundColor Red
::DMPS1:            if ($added) { Remove-StateItem 'NetAdv' $key }
::DMPS1:        }
::DMPS1:    }
::DMPS1:
::DMPS1:    $ids = @(Get-NetAdapter -Physical -ErrorAction SilentlyContinue | ForEach-Object { $_.PnPDeviceID })
::DMPS1:    $w = Disable-WmiPower $ids
::DMPS1:    Write-Host "  [OFF] “Allow the computer to turn off this device to save power” disabled for adapters: $w" -ForegroundColor Green
::DMPS1:
::DMPS1:    foreach ($name in @($touched | Select-Object -Unique)) {
::DMPS1:        Write-Host "  Restarting adapter $name..." -ForegroundColor DarkGray
::DMPS1:        Restart-NetAdapter -Name $name -Confirm:$false -ErrorAction SilentlyContinue
::DMPS1:    }
::DMPS1:}
::DMPS1:
::DMPS1:function Invoke-Timer {
::DMPS1:    $hpet = @(Get-HpetDevice)
::DMPS1:    Write-Host 'High Precision Event Timer (HPET):' -ForegroundColor Cyan
::DMPS1:    if ($hpet.Count -eq 0) { Write-Host '  • HPET device not found (it may be disabled in BIOS)' }
::DMPS1:    else { Write-Host "  • Device: $($hpet[0].FriendlyName) — $($hpet[0].Status)" }
::DMPS1:    $upc = Get-BcdValue 'useplatformclock'
::DMPS1:    $ddt = Get-BcdValue 'disabledynamictick'
::DMPS1:    Write-Host "  • useplatformclock: $(if ($upc) { $upc } else { 'not set' })  → will be removed"
::DMPS1:    Write-Host "  • disabledynamictick: $(if ($ddt) { $ddt } else { 'not set' })  → yes"
::DMPS1:    Write-Host ''
::DMPS1:    Write-Host 'The effect on Windows 10/11 is debated; frame pacing may improve or worsen.' -ForegroundColor Yellow
::DMPS1:    Write-Host 'Compare before and after with benchmarks such as CapFrameX. Use “Restore” to undo changes.' -ForegroundColor Yellow
::DMPS1:    if (Test-IsLaptop) { Write-Host 'Disabling dynamic tick may increase laptop battery use.' -ForegroundColor Yellow }
::DMPS1:    if (-not (Confirm-Action 'Apply these settings?')) { return }
::DMPS1:
::DMPS1:    Confirm-BitLocker
::DMPS1:    New-RestorePointSafe
::DMPS1:    Set-BcdTweak 'useplatformclock' ''
::DMPS1:    Set-BcdTweak 'disabledynamictick' 'yes'
::DMPS1:    $active = @($hpet | Where-Object { $_.Status -eq 'OK' })
::DMPS1:    if ($active.Count -gt 0) { Disable-Devices $active 'HPET' | Out-Null }
::DMPS1:    $script:NeedReboot = $true
::DMPS1:}
::DMPS1:
::DMPS1:function Invoke-Scan {
::DMPS1:    Show-List @(Get-UnusedUsbHubs) 'Unused USB hubs:'
::DMPS1:    Write-Host ''
::DMPS1:    Show-List @(Get-UnusedRootPorts) 'Empty PCIe root ports:'
::DMPS1:    Write-Host ''
::DMPS1:
::DMPS1:    Write-Host 'Power plan (0 = power saving disabled):' -ForegroundColor Cyan
::DMPS1:    $scheme = Get-ActiveSchemeGuid
::DMPS1:    foreach ($t in $PowerTweaks) {
::DMPS1:        $v = Get-PowerCfgValue $scheme $t.Sub $t.Setting
::DMPS1:        if ($v) { Write-Host "  • $($t.Name): AC $($v.AC), DC $($v.DC)" }
::DMPS1:        else    { Write-Host "  • $($t.Name): unavailable on this system" -ForegroundColor DarkGray }
::DMPS1:    }
::DMPS1:    Write-Host ''
::DMPS1:
::DMPS1:    Write-Host 'Network adapter power saving (will be disabled):' -ForegroundColor Cyan
::DMPS1:    $net = @(Get-NetPowerProps)
::DMPS1:    if ($net.Count -eq 0) { Write-Host '  — nothing to disable' -ForegroundColor DarkGray }
::DMPS1:    foreach ($x in $net) { Write-Host "  • [$($x.Adapter)] $($x.DisplayName): $($x.CurrentDisplay)" }
::DMPS1:    Write-Host ''
::DMPS1:
::DMPS1:    Write-Host 'Timer:' -ForegroundColor Cyan
::DMPS1:    $hpet = @(Get-HpetDevice)
::DMPS1:    if ($hpet.Count -eq 0) { Write-Host '  • HPET: not found' } else { Write-Host "  • HPET: $($hpet[0].Status)" }
::DMPS1:    $upc = Get-BcdValue 'useplatformclock'
::DMPS1:    $ddt = Get-BcdValue 'disabledynamictick'
::DMPS1:    Write-Host "  • useplatformclock: $(if ($upc) { $upc } else { 'not set' })"
::DMPS1:    Write-Host "  • disabledynamictick: $(if ($ddt) { $ddt } else { 'not set' })"
::DMPS1:    Write-Host ''
::DMPS1:
::DMPS1:    $s = $script:State
::DMPS1:    Write-Host 'Saved for restore:' -ForegroundColor Cyan
::DMPS1:    Write-Host "  devices: $(@($s.Devices).Count), registry: $(@($s.Registry).Count), power checkboxes: $(@($s.WmiPower).Count), network: $(@($s.NetAdv).Count), power plan: $(@($s.PowerCfg).Count), boot: $(@($s.Bcd).Count)"
::DMPS1:}
::DMPS1:
::DMPS1:function Invoke-Restore {
::DMPS1:    $s = $script:State
::DMPS1:    $total = 0
::DMPS1:    foreach ($k in $StateKeys) { $total += @($s.$k).Count }
::DMPS1:    if ($total -eq 0) { Write-Host 'This tool has not made any changes, so there is nothing to restore.' -ForegroundColor DarkGray; return }
::DMPS1:    if (-not (Confirm-Action "Restore all saved changes ($total items)?")) { return }
::DMPS1:
::DMPS1:    # Сеть
::DMPS1:    $adapters = @()
::DMPS1:    foreach ($r in @($s.NetAdv)) {
::DMPS1:        try {
::DMPS1:            if (-not (Get-NetAdapter -Name $r.Adapter -ErrorAction SilentlyContinue)) {
::DMPS1:                Write-Host "  [—] adapter $($r.Adapter) not found; skipping" -ForegroundColor DarkGray
::DMPS1:            } elseif ([string]::IsNullOrEmpty($r.Value)) {
::DMPS1:                Reset-NetAdapterAdvancedProperty -Name $r.Adapter -RegistryKeyword $r.Keyword -NoRestart -ErrorAction Stop
::DMPS1:                $adapters += $r.Adapter
::DMPS1:            } else {
::DMPS1:                Set-NetAdapterAdvancedProperty -Name $r.Adapter -RegistryKeyword $r.Keyword -RegistryValue $r.Value -NoRestart -ErrorAction Stop
::DMPS1:                $adapters += $r.Adapter
::DMPS1:            }
::DMPS1:            Write-Host "  [ON] [$($r.Adapter)] $($r.DisplayName)" -ForegroundColor Green
::DMPS1:            Remove-StateItem 'NetAdv' $r.Key
::DMPS1:        } catch {
::DMPS1:            Write-Host "  [ERROR] [$($r.Adapter)] $($r.DisplayName): $($_.Exception.Message)" -ForegroundColor Red
::DMPS1:        }
::DMPS1:    }
::DMPS1:    foreach ($name in @($adapters | Select-Object -Unique)) {
::DMPS1:        Restart-NetAdapter -Name $name -Confirm:$false -ErrorAction SilentlyContinue
::DMPS1:    }
::DMPS1:
::DMPS1:    # План питания
::DMPS1:    foreach ($r in @($s.PowerCfg)) {
::DMPS1:        powercfg /setacvalueindex $r.Scheme $r.Sub $r.Setting $r.AC | Out-Null
::DMPS1:        powercfg /setdcvalueindex $r.Scheme $r.Sub $r.Setting $r.DC | Out-Null
::DMPS1:        Write-Host "  [ON] $($r.Name)" -ForegroundColor Green
::DMPS1:        Remove-StateItem 'PowerCfg' $r.Key
::DMPS1:    }
::DMPS1:    powercfg /setactive SCHEME_CURRENT | Out-Null
::DMPS1:
::DMPS1:    # Галочки энергосбережения
::DMPS1:    $wmi = @(Get-CimInstance -Namespace root\wmi -ClassName MSPower_DeviceEnable -ErrorAction SilentlyContinue)
::DMPS1:    $wOk = 0
::DMPS1:    foreach ($r in @($s.WmiPower)) {
::DMPS1:        $inst = $wmi | Where-Object { $_.InstanceName -eq $r.InstanceName } | Select-Object -First 1
::DMPS1:        if ($inst) {
::DMPS1:            try { Set-CimInstance -InputObject $inst -Property @{ Enable = [bool]$r.Enable } -ErrorAction Stop; $wOk++ } catch { continue }
::DMPS1:        }
::DMPS1:        Remove-StateItem 'WmiPower' $r.Key
::DMPS1:    }
::DMPS1:    if ($wOk -gt 0) { Write-Host "  [ON] Power-saving checkboxes restored: $wOk" -ForegroundColor Green }
::DMPS1:
::DMPS1:    # Реестр
::DMPS1:    $rOk = 0
::DMPS1:    foreach ($r in @($s.Registry)) {
::DMPS1:        try {
::DMPS1:            if (Test-Path -LiteralPath $r.Path) {
::DMPS1:                if ($r.Existed) {
::DMPS1:                    if ($r.Kind -eq 'Binary') {
::DMPS1:                        New-ItemProperty -LiteralPath $r.Path -Name $r.Name -PropertyType Binary -Value ([Convert]::FromBase64String($r.Value)) -Force -ErrorAction Stop | Out-Null
::DMPS1:                    } else {
::DMPS1:                        New-ItemProperty -LiteralPath $r.Path -Name $r.Name -PropertyType DWord -Value ([int]$r.Value) -Force -ErrorAction Stop | Out-Null
::DMPS1:                    }
::DMPS1:                } else {
::DMPS1:                    Remove-ItemProperty -LiteralPath $r.Path -Name $r.Name -ErrorAction SilentlyContinue
::DMPS1:                }
::DMPS1:                $rOk++
::DMPS1:            }
::DMPS1:            Remove-StateItem 'Registry' $r.Key
::DMPS1:        } catch {
::DMPS1:            Write-Host "  [ERROR] registry $($r.Name): $($_.Exception.Message)" -ForegroundColor Red
::DMPS1:        }
::DMPS1:    }
::DMPS1:    if ($rOk -gt 0) { Write-Host "  [ON] Registry settings restored: $rOk" -ForegroundColor Green }
::DMPS1:
::DMPS1:    # Параметры загрузки
::DMPS1:    if (@($s.Bcd).Count -gt 0) { Confirm-BitLocker }
::DMPS1:    foreach ($r in @($s.Bcd)) {
::DMPS1:        if ($r.Existed) {
::DMPS1:            $v = if ("$($r.Value)" -match '^(Yes|Да|On|True)$') { 'yes' } else { 'no' }
::DMPS1:            bcdedit /set '{current}' $r.Name $v | Out-Null
::DMPS1:        } else {
::DMPS1:            bcdedit /deletevalue '{current}' $r.Name 2>$null | Out-Null
::DMPS1:        }
::DMPS1:        Write-Host "  [ON] boot: $($r.Name)" -ForegroundColor Green
::DMPS1:        Remove-StateItem 'Bcd' $r.Key
::DMPS1:    }
::DMPS1:
::DMPS1:    # Устройства
::DMPS1:    foreach ($d in @($s.Devices)) {
::DMPS1:        try {
::DMPS1:            Enable-PnpDevice -InstanceId $d.InstanceId -Confirm:$false -ErrorAction Stop
::DMPS1:            Write-Host "  [ON] $($d.FriendlyName)" -ForegroundColor Green
::DMPS1:            Remove-StateItem 'Devices' $d.Key
::DMPS1:        } catch {
::DMPS1:            if (-not (Get-PnpDevice -InstanceId $d.InstanceId -ErrorAction SilentlyContinue)) {
::DMPS1:                Remove-StateItem 'Devices' $d.Key
::DMPS1:            } else {
::DMPS1:                Write-Host "  [ERROR] $($d.FriendlyName): $($_.Exception.Message)" -ForegroundColor Red
::DMPS1:            }
::DMPS1:        }
::DMPS1:    }
::DMPS1:    $script:NeedReboot = $true
::DMPS1:}
::DMPS1:
::DMPS1:function Invoke-All {
::DMPS1:    Invoke-Usb;       Write-Host ''
::DMPS1:    Invoke-Pcie;      Write-Host ''
::DMPS1:    Invoke-PortPower; Write-Host ''
::DMPS1:    Invoke-Net;       Write-Host ''
::DMPS1:    Invoke-Timer
::DMPS1:}
::DMPS1:
::DMPS1:function Show-Menu {
::DMPS1:    while ($true) {
::DMPS1:        Show-Banner
::DMPS1:        Write-Host '  1 — Scan (no changes)'
::DMPS1:        Write-Host '  2 — Disable unused USB hubs'
::DMPS1:        Write-Host '  3 — Disable empty PCIe root ports'
::DMPS1:        Write-Host '  4 — Disable power saving on active ports (USB / PCIe)'
::DMPS1:        Write-Host '  5 — Disable network adapter power saving (EEE, Green Ethernet, etc.)'
::DMPS1:        Write-Host '  6 — Timer settings (HPET, dynamic tick)'
::DMPS1:        Write-Host '  7 — Apply all (items 2–6)'
::DMPS1:        Write-Host '  8 — Restore all changes made by this tool'
::DMPS1:        Write-Host '  0 — Exit'
::DMPS1:        Write-Host ''
::DMPS1:        $choice = Read-Host 'Select an option'
::DMPS1:        Write-Host ''
::DMPS1:        if ($choice -eq '0') { return }
::DMPS1:        $needRebootBefore = $script:NeedReboot
::DMPS1:        switch ($choice) {
::DMPS1:            '1' { Invoke-Scan }
::DMPS1:            '2' { Invoke-Usb }
::DMPS1:            '3' { Invoke-Pcie }
::DMPS1:            '4' { Invoke-PortPower }
::DMPS1:            '5' { Invoke-Net }
::DMPS1:            '6' { Invoke-Timer }
::DMPS1:            '7' { Invoke-All }
::DMPS1:            '8' { Invoke-Restore }
::DMPS1:            default { Write-Host 'Invalid option.' -ForegroundColor DarkGray }
::DMPS1:        }
::DMPS1:        if ($script:NeedReboot -and -not $needRebootBefore) {
::DMPS1:            Write-Host 'Restart your PC for all changes to take effect.' -ForegroundColor Yellow
::DMPS1:        }
::DMPS1:        Write-Host ''
::DMPS1:        if ($choice -eq '1') {
::DMPS1:            Read-Host 'Scan complete. Review the findings above, then press Enter to return to the menu' | Out-Null
::DMPS1:        } else {
::DMPS1:            Read-Host 'Press Enter to return to the menu' | Out-Null
::DMPS1:        }
::DMPS1:    }
::DMPS1:}
::DMPS1:
::DMPS1:# ================== Запуск ==================
::DMPS1:$script:State = Read-State
::DMPS1:Show-Banner
::DMPS1:switch ($Mode) {
::DMPS1:    'Menu'      { Show-Menu }
::DMPS1:    'Scan'      { Invoke-Scan }
::DMPS1:    'Usb'       { Invoke-Usb }
::DMPS1:    'Pcie'      { Invoke-Pcie }
::DMPS1:    'PortPower' { Invoke-PortPower }
::DMPS1:    'Net'       { Invoke-Net }
::DMPS1:    'Timer'     { Invoke-Timer }
::DMPS1:    'All'       { Invoke-All }
::DMPS1:    'Restore'   { Invoke-Restore }
::DMPS1:}
::DMPS1:if ($Mode -ne 'Menu') {
::DMPS1:    if ($script:NeedReboot) {
::DMPS1:        Write-Host 'Restart your PC for all changes to take effect.' -ForegroundColor Yellow
::DMPS1:        Write-Host ''
::DMPS1:    }
::DMPS1:    Write-Host ''
::DMPS1:    if ($Mode -eq 'Scan') {
::DMPS1:        Read-Host 'Scan complete. Review the findings above, then press Enter to exit' | Out-Null
::DMPS1:    } else {
::DMPS1:        Read-Host 'Done. Press Enter to exit' | Out-Null
::DMPS1:    }
::DMPS1:}
::USBSCAN:#requires -Version 5.1
::USBSCAN:<#
::USBSCAN:.SYNOPSIS
::USBSCAN:    Анализатор задержки USB — подсчёт hopов между deviceм и CPU
::USBSCAN:.DESCRIPTION
::USBSCAN:    Показывает топологию USB с точки зрения CPU.
::USBSCAN:    CHIP 0 = directly to CPU, CHIP 1 = through chipset, CHIP 2+ = through a hubы
::USBSCAN:    Больше hopов = больше задержка.
::USBSCAN:
::USBSCAN:    База устройств из Linux kernel xhci-pci.c + pci.ids.
::USBSCAN:#>
::USBSCAN:
::USBSCAN:# =============================================================================
::USBSCAN:# ПОЛНАЯ БАЗА ID УСТРОЙСТВ (из Linux kernel xhci-pci.c + pci.ids)
::USBSCAN:# =============================================================================
::USBSCAN:
::USBSCAN:# Intel CPU-Integrated (CHIP 0 — НАИМЕНЬШАЯ ЗАДЕРЖКА)
::USBSCAN:$IntelCpuIntegrated = @{
::USBSCAN:    '8a13' = @{ Name = "Ice Lake Thunderbolt 3 USB Controller"; Platform = "Ice Lake (10th Gen)"; USB = "USB 3.2/TB3"; Year = "2019" }
::USBSCAN:    '9a13' = @{ Name = "Tiger Lake-LP Thunderbolt 4 USB Controller"; Platform = "Tiger Lake (11th Gen)"; USB = "USB4/TB4"; Year = "2020" }
::USBSCAN:    '9a17' = @{ Name = "Tiger Lake-H Thunderbolt 4 USB Controller"; Platform = "Tiger Lake-H (11th Gen)"; USB = "USB4/TB4"; Year = "2021" }
::USBSCAN:    '461e' = @{ Name = "Alder Lake-P Thunderbolt 4 USB Controller"; Platform = "Alder Lake (12th Gen)"; USB = "USB4/TB4"; Year = "2022" }
::USBSCAN:    '464e' = @{ Name = "Alder Lake-N Processor USB 3.2 xHCI Controller"; Platform = "Alder Lake-N"; USB = "USB 3.2"; Year = "2023" }
::USBSCAN:    'a71e' = @{ Name = "Raptor Lake-P Thunderbolt 4 USB Controller"; Platform = "Raptor Lake (13th Gen)"; USB = "USB4/TB4"; Year = "2023" }
::USBSCAN:    '7ec0' = @{ Name = "Meteor Lake-P Thunderbolt 4 USB Controller"; Platform = "Meteor Lake (Core Ultra)"; USB = "USB4/TB4"; Year = "2024" }
::USBSCAN:    'a831' = @{ Name = "Lunar Lake-M Thunderbolt 4 USB Controller"; Platform = "Lunar Lake"; USB = "USB4/TB4"; Year = "2024" }
::USBSCAN:}
::USBSCAN:
::USBSCAN:# Intel PCH/Chipset (CHIP 1)
::USBSCAN:$IntelPch = @{
::USBSCAN:    '7f6e' = @{ Name = "800 Series PCH USB 3.1 xHCI HC"; Platform = "800 Series PCH"; USB = "USB 3.1"; Year = "2024" }
::USBSCAN:    '7a60' = @{ Name = "Raptor Lake USB 3.2 Gen 2x2 XHCI Host Controller"; Platform = "700 Series PCH"; USB = "USB 3.2 Gen 2x2 (20Gbps)"; Year = "2023" }
::USBSCAN:    '7a61' = @{ Name = "Raptor Lake USB 3.2 Gen 1x1 xDCI Device Controller"; Platform = "700 Series PCH"; USB = "USB 3.2 Gen 1"; Year = "2023" }
::USBSCAN:    '7ae0' = @{ Name = "Alder Lake-S PCH USB 3.2 Gen 2x2 XHCI Controller"; Platform = "600 Series PCH (Desktop)"; USB = "USB 3.2 Gen 2x2 (20Gbps)"; Year = "2021" }
::USBSCAN:    '51ed' = @{ Name = "Alder Lake PCH USB 3.2 xHCI Host Controller"; Platform = "600 Series PCH"; USB = "USB 3.2"; Year = "2022" }
::USBSCAN:    '54ed' = @{ Name = "Alder Lake-N PCH USB 3.2 Gen 2x1 xHCI Host Controller"; Platform = "Alder Lake-N PCH"; USB = "USB 3.2 Gen 2 (10Gbps)"; Year = "2023" }
::USBSCAN:    '7e7d' = @{ Name = "Meteor Lake-P USB 3.2 Gen 2x1 xHCI Host Controller"; Platform = "Meteor Lake PCH"; USB = "USB 3.2 Gen 2"; Year = "2024" }
::USBSCAN:    '777d' = @{ Name = "Arrow Lake USB 3.2 xHCI Controller"; Platform = "Arrow Lake"; USB = "USB 3.2"; Year = "2024" }
::USBSCAN:    'a87d' = @{ Name = "Lunar Lake-M USB 3.2 Gen 2x1 xHCI Host Controller"; Platform = "Lunar Lake PCH"; USB = "USB 3.2 Gen 2"; Year = "2024" }
::USBSCAN:    'a0ed' = @{ Name = "Tiger Lake-LP USB 3.2 Gen 2x1 xHCI Host Controller"; Platform = "500 Series PCH"; USB = "USB 3.2 Gen 2 (10Gbps)"; Year = "2020" }
::USBSCAN:    '43ed' = @{ Name = "Tiger Lake-H USB 3.2 Gen 2x1 xHCI Host Controller"; Platform = "500 Series PCH-H"; USB = "USB 3.2 Gen 2"; Year = "2021" }
::USBSCAN:    'a3af' = @{ Name = "Comet Lake PCH-V USB Controller"; Platform = "400 Series PCH"; USB = "USB 3.1"; Year = "2020" }
::USBSCAN:    '02ed' = @{ Name = "Comet Lake PCH-LP USB 3.1 xHCI Host Controller"; Platform = "400 Series PCH-LP"; USB = "USB 3.1"; Year = "2020" }
::USBSCAN:    '06ed' = @{ Name = "Comet Lake USB 3.1 xHCI Host Controller"; Platform = "400 Series PCH"; USB = "USB 3.1"; Year = "2020" }
::USBSCAN:    'a36d' = @{ Name = "Cannon Lake PCH USB 3.1 xHCI Host Controller"; Platform = "300 Series PCH"; USB = "USB 3.1"; Year = "2018" }
::USBSCAN:    '9ded' = @{ Name = "Cannon Point-LP USB 3.1 xHCI Controller"; Platform = "300 Series PCH-LP"; USB = "USB 3.1"; Year = "2018" }
::USBSCAN:    'a2af' = @{ Name = "200 Series/Z370 Chipset Family USB 3.0 xHCI Controller"; Platform = "200 Series PCH"; USB = "USB 3.0"; Year = "2017" }
::USBSCAN:    'a12f' = @{ Name = "100 Series/C230 Series Chipset Family USB 3.0 xHCI Controller"; Platform = "100 Series PCH"; USB = "USB 3.0"; Year = "2015" }
::USBSCAN:    '9d2f' = @{ Name = "Sunrise Point-LP USB 3.0 xHCI Controller"; Platform = "100 Series PCH-LP"; USB = "USB 3.0"; Year = "2015" }
::USBSCAN:    '8cb1' = @{ Name = "9 Series Chipset Family USB xHCI Controller"; Platform = "9 Series PCH"; USB = "USB 3.0"; Year = "2014" }
::USBSCAN:    '9cb1' = @{ Name = "Wildcat Point-LP USB xHCI Controller"; Platform = "9 Series PCH-LP"; USB = "USB 3.0"; Year = "2014" }
::USBSCAN:    '8c31' = @{ Name = "8 Series/C220 Series Chipset Family USB xHCI"; Platform = "8 Series PCH"; USB = "USB 3.0"; Year = "2013" }
::USBSCAN:    '9c31' = @{ Name = "8 Series USB xHCI HC"; Platform = "8 Series PCH-LP"; USB = "USB 3.0"; Year = "2013" }
::USBSCAN:    '1e31' = @{ Name = "7 Series/C210 Series Chipset Family USB xHCI Host Controller"; Platform = "7 Series PCH"; USB = "USB 3.0"; Year = "2012" }
::USBSCAN:    '8d31' = @{ Name = "C610/X99 series chipset USB xHCI Host Controller"; Platform = "X99/C610 (HEDT/Server)"; USB = "USB 3.0"; Year = "2014" }
::USBSCAN:    'a1af' = @{ Name = "C620 Series Chipset Family USB 3.0 xHCI Controller"; Platform = "C620 (Server)"; USB = "USB 3.0"; Year = "2017" }
::USBSCAN:}
::USBSCAN:
::USBSCAN:# Intel Thunderbolt (CHIP 0 — прикреплён к CPU)
::USBSCAN:$IntelThunderbolt = @{
::USBSCAN:    '5782' = @{ Name = "JHL9580 Thunderbolt 5 USB Controller"; Platform = "Barlow Ridge Host 80G"; USB = "USB4/TB5 (80Gbps)"; Year = "2024" }
::USBSCAN:    '5785' = @{ Name = "JHL9540 Thunderbolt 4 USB Controller"; Platform = "Barlow Ridge Host 40G"; USB = "USB4/TB4 (40Gbps)"; Year = "2024" }
::USBSCAN:    '5787' = @{ Name = "JHL9480 Thunderbolt 5 USB Controller"; Platform = "Barlow Ridge Hub 80G"; USB = "USB4/TB5 (80Gbps)"; Year = "2024" }
::USBSCAN:    '57a5' = @{ Name = "JHL9440 Thunderbolt 4 USB Controller"; Platform = "Barlow Ridge Hub 40G"; USB = "USB4/TB4 (40Gbps)"; Year = "2024" }
::USBSCAN:    '1138' = @{ Name = "Thunderbolt 4 USB Controller [Maple Ridge 4C]"; Platform = "Maple Ridge 4C"; USB = "USB4/TB4 (40Gbps)"; Year = "2020" }
::USBSCAN:    '1135' = @{ Name = "Thunderbolt 4 USB Controller [Maple Ridge 2C]"; Platform = "Maple Ridge 2C"; USB = "USB4/TB4 (40Gbps)"; Year = "2020" }
::USBSCAN:    '0b27' = @{ Name = "Thunderbolt 4 USB Controller [Goshen Ridge]"; Platform = "Goshen Ridge"; USB = "USB4/TB4 (40Gbps)"; Year = "2020" }
::USBSCAN:    '15e9' = @{ Name = "JHL7540 Thunderbolt 3 USB Controller [Titan Ridge 2C]"; Platform = "Titan Ridge 2C"; USB = "USB 3.1/TB3 (40Gbps)"; Year = "2018" }
::USBSCAN:    '15ec' = @{ Name = "JHL7540 Thunderbolt 3 USB Controller [Titan Ridge 4C]"; Platform = "Titan Ridge 4C"; USB = "USB 3.1/TB3 (40Gbps)"; Year = "2018" }
::USBSCAN:    '15f0' = @{ Name = "JHL7440 Thunderbolt 3 USB Controller [Titan Ridge DD]"; Platform = "Titan Ridge DD"; USB = "USB 3.1/TB3 (40Gbps)"; Year = "2018" }
::USBSCAN:    '15b5' = @{ Name = "DSL6340 USB 3.1 Controller [Alpine Ridge 2C]"; Platform = "Alpine Ridge 2C"; USB = "USB 3.1/TB3 (40Gbps)"; Year = "2015" }
::USBSCAN:    '15b6' = @{ Name = "DSL6540 USB 3.1 Controller [Alpine Ridge 4C]"; Platform = "Alpine Ridge 4C"; USB = "USB 3.1/TB3 (40Gbps)"; Year = "2015" }
::USBSCAN:    '15c1' = @{ Name = "JHL6240 Thunderbolt 3 USB 3.1 Controller [Alpine Ridge LP]"; Platform = "Alpine Ridge LP"; USB = "USB 3.1/TB3"; Year = "2016" }
::USBSCAN:    '15d4' = @{ Name = "JHL6540 Thunderbolt 3 USB Controller [Alpine Ridge 4C]"; Platform = "Alpine Ridge 4C C-step"; USB = "USB 3.1/TB3 (40Gbps)"; Year = "2016" }
::USBSCAN:    '15db' = @{ Name = "JHL6340 Thunderbolt 3 USB 3.1 Controller [Alpine Ridge 2C]"; Platform = "Alpine Ridge 2C C-step"; USB = "USB 3.1/TB3 (40Gbps)"; Year = "2016" }
::USBSCAN:}
::USBSCAN:
::USBSCAN:# AMD CPU-Integrated (CHIP 0 — НАИМЕНЬШАЯ ЗАДЕРЖКА)
::USBSCAN:$AmdCpuIntegrated = @{
::USBSCAN:    # Raphael / Granite Ridge (Ryzen 7000/9000)
::USBSCAN:    '15b6' = @{ Name = "Raphael/Granite Ridge USB 3.1 xHCI"; Platform = "Ryzen 7000/9000 Desktop (AM5)"; USB = "USB 3.1"; Year = "2022" }
::USBSCAN:    '15b7' = @{ Name = "Raphael/Granite Ridge USB 3.1 xHCI"; Platform = "Ryzen 7000/9000 Desktop (AM5)"; USB = "USB 3.1"; Year = "2022" }
::USBSCAN:    '15b8' = @{ Name = "Raphael/Granite Ridge USB 2.0 xHCI"; Platform = "Ryzen 7000/9000 Desktop (AM5)"; USB = "USB 2.0"; Year = "2022" }
::USBSCAN:    # Strix Halo (Zen 5)
::USBSCAN:    '1587' = @{ Name = "Strix Halo USB 3.1 xHCI"; Platform = "Strix Halo (Zen 5)"; USB = "USB 3.1"; Year = "2024" }
::USBSCAN:    '1588' = @{ Name = "Strix Halo USB 3.1 xHCI"; Platform = "Strix Halo (Zen 5)"; USB = "USB 3.1"; Year = "2024" }
::USBSCAN:    '1589' = @{ Name = "Strix Halo USB 3.1 xHCI"; Platform = "Strix Halo (Zen 5)"; USB = "USB 3.1"; Year = "2024" }
::USBSCAN:    '158b' = @{ Name = "Strix Halo USB 3.1 xHCI"; Platform = "Strix Halo (Zen 5)"; USB = "USB 3.1"; Year = "2024" }
::USBSCAN:    '158d' = @{ Name = "Strix Halo USB4 Host Router"; Platform = "Strix Halo (Zen 5)"; USB = "USB4"; Year = "2024" }
::USBSCAN:    '158e' = @{ Name = "Strix Halo USB4 Host Router"; Platform = "Strix Halo (Zen 5)"; USB = "USB4"; Year = "2024" }
::USBSCAN:    # Rembrandt (Ryzen 6000 Mobile)
::USBSCAN:    '161a' = @{ Name = "Rembrandt USB4 XHCI controller"; Platform = "Ryzen 6000 Mobile (Zen 3+)"; USB = "USB4"; Year = "2022" }
::USBSCAN:    '161b' = @{ Name = "Rembrandt USB4 XHCI controller"; Platform = "Ryzen 6000 Mobile (Zen 3+)"; USB = "USB4"; Year = "2022" }
::USBSCAN:    '161c' = @{ Name = "Rembrandt USB4 XHCI controller"; Platform = "Ryzen 6000 Mobile (Zen 3+)"; USB = "USB4"; Year = "2022" }
::USBSCAN:    '161d' = @{ Name = "Rembrandt USB4 XHCI controller"; Platform = "Ryzen 6000 Mobile (Zen 3+)"; USB = "USB4"; Year = "2022" }
::USBSCAN:    '161e' = @{ Name = "Rembrandt USB4 XHCI controller"; Platform = "Ryzen 6000 Mobile (Zen 3+)"; USB = "USB4"; Year = "2022" }
::USBSCAN:    '161f' = @{ Name = "Rembrandt USB4 XHCI controller"; Platform = "Ryzen 6000 Mobile (Zen 3+)"; USB = "USB4"; Year = "2022" }
::USBSCAN:    '15d6' = @{ Name = "Rembrandt USB4 XHCI controller"; Platform = "Ryzen 6000 Mobile (Zen 3+)"; USB = "USB4"; Year = "2022" }
::USBSCAN:    '15d7' = @{ Name = "Rembrandt USB4 XHCI controller"; Platform = "Ryzen 6000 Mobile (Zen 3+)"; USB = "USB4"; Year = "2022" }
::USBSCAN:    '162e' = @{ Name = "Rembrandt USB4/Thunderbolt NHI controller"; Platform = "Ryzen 6000 Mobile (Zen 3+)"; USB = "USB4/TB"; Year = "2022" }
::USBSCAN:    '162f' = @{ Name = "Rembrandt USB4/Thunderbolt NHI controller"; Platform = "Ryzen 6000 Mobile (Zen 3+)"; USB = "USB4/TB"; Year = "2022" }
::USBSCAN:    # Phoenix (Ryzen 7040)
::USBSCAN:    '15c4' = @{ Name = "Phoenix USB4/Thunderbolt NHI controller"; Platform = "Ryzen 7040 Mobile (Zen 4)"; USB = "USB4/TB"; Year = "2023" }
::USBSCAN:    '15c5' = @{ Name = "Phoenix USB4/Thunderbolt NHI controller"; Platform = "Ryzen 7040 Mobile (Zen 4)"; USB = "USB4/TB"; Year = "2023" }
::USBSCAN:    '1668' = @{ Name = "Pink Sardine USB4/Thunderbolt NHI controller"; Platform = "Pink Sardine"; USB = "USB4/TB"; Year = "2023" }
::USBSCAN:    '1669' = @{ Name = "Pink Sardine USB4/Thunderbolt NHI controller"; Platform = "Pink Sardine"; USB = "USB4/TB"; Year = "2023" }
::USBSCAN:    # Renoir / Cezanne (Ryzen 4000/5000 APU)
::USBSCAN:    '1639' = @{ Name = "Renoir/Cezanne USB 3.1"; Platform = "Ryzen 4000/5000 APU (Zen 2/3)"; USB = "USB 3.1"; Year = "2020" }
::USBSCAN:    # Raven Ridge / Picasso (Ryzen 2000/3000 APU)
::USBSCAN:    '15e0' = @{ Name = "Raven USB 3.1"; Platform = "Ryzen 2000 APU (Zen)"; USB = "USB 3.1"; Year = "2018" }
::USBSCAN:    '15e1' = @{ Name = "Raven USB 3.1"; Platform = "Ryzen 2000 APU (Zen)"; USB = "USB 3.1"; Year = "2018" }
::USBSCAN:    '15e5' = @{ Name = "Raven2 USB 3.1"; Platform = "Ryzen 3000 APU (Zen+)"; USB = "USB 3.1"; Year = "2019" }
::USBSCAN:    # Matisse / Vermeer (Ryzen 3000/5000 Desktop)
::USBSCAN:    '149c' = @{ Name = "Matisse USB 3.0 Host Controller"; Platform = "Ryzen 3000/5000 Desktop (Zen 2/3)"; USB = "USB 3.0"; Year = "2019" }
::USBSCAN:    '148c' = @{ Name = "Starship USB 3.0 Host Controller"; Platform = "EPYC Rome / Threadripper 3rd Gen"; USB = "USB 3.0"; Year = "2019" }
::USBSCAN:    # Zeppelin (Ryzen 1000)
::USBSCAN:    '145f' = @{ Name = "Zeppelin USB 3.0 xHCI Compliant Host Controller"; Platform = "Ryzen 1000 (Zen)"; USB = "USB 3.0"; Year = "2017" }
::USBSCAN:    '145c' = @{ Name = "Family 17h USB 3.0 Host Controller"; Platform = "Ryzen 1000 (Zen)"; USB = "USB 3.0"; Year = "2017" }
::USBSCAN:    # Van Gogh (Steam Deck)
::USBSCAN:    '162c' = @{ Name = "VanGogh USB2"; Platform = "Steam Deck (Van Gogh)"; USB = "USB 2.0"; Year = "2022" }
::USBSCAN:    '163a' = @{ Name = "VanGogh USB0"; Platform = "Steam Deck (Van Gogh)"; USB = "USB 3.1"; Year = "2022" }
::USBSCAN:    '163b' = @{ Name = "VanGogh USB1"; Platform = "Steam Deck (Van Gogh)"; USB = "USB 3.1"; Year = "2022" }
::USBSCAN:    # Other
::USBSCAN:    '15d4' = @{ Name = "FireFlight USB 3.1"; Platform = "FireFlight"; USB = "USB 3.1"; Year = "2020" }
::USBSCAN:    '15d5' = @{ Name = "FireFlight USB 3.1"; Platform = "FireFlight"; USB = "USB 3.1"; Year = "2020" }
::USBSCAN:    '13ed' = @{ Name = "Ariel USB 3.1 Type C (Gen2 + DP Alt)"; Platform = "Ariel"; USB = "USB 3.1 Gen 2"; Year = "2020" }
::USBSCAN:    '13ee' = @{ Name = "Ariel USB 3.1 Type A (Gen2 x 2 ports)"; Platform = "Ariel"; USB = "USB 3.1 Gen 2"; Year = "2020" }
::USBSCAN:    '1557' = @{ Name = "Turin USB 3.1 xHCI"; Platform = "EPYC Turin"; USB = "USB 3.1"; Year = "2024" }
::USBSCAN:}
::USBSCAN:
::USBSCAN:# AMD Chipset (CHIP 1)
::USBSCAN:$AmdChipset = @{
::USBSCAN:    '43fc' = @{ Name = "800 Series Chipset USB 3.x XHCI Controller"; Platform = "X870/B850 (AM5)"; USB = "USB 3.2"; Year = "2024" }
::USBSCAN:    '43fd' = @{ Name = "800 Series Chipset USB 3.x XHCI Controller"; Platform = "X870/B850 (AM5)"; USB = "USB 3.2"; Year = "2024" }
::USBSCAN:    '43f7' = @{ Name = "600 Series Chipset USB 3.2 Controller"; Platform = "X670/B650 (AM5)"; USB = "USB 3.2"; Year = "2022" }
::USBSCAN:    '43ee' = @{ Name = "500 Series Chipset USB 3.1 XHCI Controller"; Platform = "X570/B550 (AM4)"; USB = "USB 3.1"; Year = "2019" }
::USBSCAN:    '43ec' = @{ Name = "A520 Series Chipset USB 3.1 XHCI Controller"; Platform = "A520 (AM4)"; USB = "USB 3.1"; Year = "2020" }
::USBSCAN:    '43d5' = @{ Name = "400 Series Chipset USB 3.1 xHCI Compliant Host Controller"; Platform = "X470/B450 (AM4)"; USB = "USB 3.1"; Year = "2018" }
::USBSCAN:    '43b9' = @{ Name = "X370 Series Chipset USB 3.1 xHCI Controller"; Platform = "X370 (AM4)"; USB = "USB 3.1"; Year = "2017" }
::USBSCAN:    '43ba' = @{ Name = "X399 Series Chipset USB 3.1 xHCI Controller"; Platform = "X399 (Threadripper)"; USB = "USB 3.1"; Year = "2017" }
::USBSCAN:    '43bb' = @{ Name = "300 Series Chipset USB 3.1 xHCI Controller"; Platform = "B350 (AM4)"; USB = "USB 3.1"; Year = "2017" }
::USBSCAN:    '43bc' = @{ Name = "A320 USB 3.1 XHCI Host Controller"; Platform = "A320 (AM4)"; USB = "USB 3.1"; Year = "2017" }
::USBSCAN:    '7814' = @{ Name = "FCH USB XHCI Controller"; Platform = "Legacy FCH"; USB = "USB 3.0"; Year = "2013" }
::USBSCAN:    '7812' = @{ Name = "FCH USB XHCI Controller"; Platform = "Legacy FCH"; USB = "USB 3.0"; Year = "2012" }
::USBSCAN:}
::USBSCAN:
::USBSCAN:# Сторонние платы расширения (CHIP 1+)
::USBSCAN:$ThirdParty = @{
::USBSCAN:    # ASMedia (VID: 1b21)
::USBSCAN:    '1b21:1042' = @{ Name = "ASM1042 SuperSpeed USB Host Controller"; Vendor = "ASMedia"; USB = "USB 3.0 (5Gbps)"; Year = "2011" }
::USBSCAN:    '1b21:1142' = @{ Name = "ASM1042A USB 3.0 Host Controller"; Vendor = "ASMedia"; USB = "USB 3.0 (5Gbps)"; Year = "2013" }
::USBSCAN:    '1b21:1242' = @{ Name = "ASM1142 USB 3.1 Host Controller"; Vendor = "ASMedia"; USB = "USB 3.1 Gen 2 (10Gbps)"; Year = "2015" }
::USBSCAN:    '1b21:1343' = @{ Name = "ASM1143 USB 3.1 Host Controller"; Vendor = "ASMedia"; USB = "USB 3.1 Gen 2 (10Gbps)"; Year = "2017" }
::USBSCAN:    '1b21:2142' = @{ Name = "ASM2142/ASM3142 USB 3.1 Host Controller"; Vendor = "ASMedia"; USB = "USB 3.1 Gen 2 (10Gbps)"; Year = "2016" }
::USBSCAN:    '1b21:3042' = @{ Name = "ASM3042 USB 3.2 Gen 1 xHCI Controller"; Vendor = "ASMedia"; USB = "USB 3.2 Gen 1 (5Gbps)"; Year = "2019" }
::USBSCAN:    '1b21:3142' = @{ Name = "ASM3142 USB 3.2 Gen 2x1 xHCI Controller"; Vendor = "ASMedia"; USB = "USB 3.2 Gen 2 (10Gbps)"; Year = "2019" }
::USBSCAN:    '1b21:3242' = @{ Name = "ASM3242 USB 3.2 Host Controller"; Vendor = "ASMedia"; USB = "USB 3.2 Gen 2x2 (20Gbps)"; Year = "2020" }
::USBSCAN:    '1b21:2425' = @{ Name = "ASM4242 USB 4 / Thunderbolt 3 Host Router"; Vendor = "ASMedia"; USB = "USB4/TB3 (40Gbps)"; Year = "2022" }
::USBSCAN:    '1b21:2426' = @{ Name = "ASM4242 USB 3.2 xHCI Controller"; Vendor = "ASMedia"; USB = "USB 3.2"; Year = "2022" }
::USBSCAN:    # VIA (VID: 1106)
::USBSCAN:    '1106:3483' = @{ Name = "VL805/806 xHCI USB 3.0 Controller"; Vendor = "VIA"; USB = "USB 3.0 (5Gbps)"; Year = "2014" }
::USBSCAN:    '1106:3432' = @{ Name = "VL800/801 xHCI USB 3.0 Controller"; Vendor = "VIA"; USB = "USB 3.0 (5Gbps)"; Year = "2012" }
::USBSCAN:    # Fresco Logic (VID: 1b73)
::USBSCAN:    '1b73:1000' = @{ Name = "FL1000G USB 3.0 Host Controller"; Vendor = "Fresco Logic"; USB = "USB 3.0 (5Gbps)"; Year = "2010" }
::USBSCAN:    '1b73:1009' = @{ Name = "FL1009 USB 3.0 Host Controller"; Vendor = "Fresco Logic"; USB = "USB 3.0 (5Gbps)"; Year = "2011" }
::USBSCAN:    '1b73:1100' = @{ Name = "FL1100 USB 3.0 Host Controller"; Vendor = "Fresco Logic"; USB = "USB 3.0 (5Gbps)"; Year = "2012" }
::USBSCAN:    '1b73:1400' = @{ Name = "FL1400 USB 3.0 Host Controller"; Vendor = "Fresco Logic"; USB = "USB 3.0 (5Gbps)"; Year = "2014" }
::USBSCAN:    # Etron (VID: 1b6f)
::USBSCAN:    '1b6f:7023' = @{ Name = "EJ168 USB 3.0 Host Controller"; Vendor = "Etron"; USB = "USB 3.0 (5Gbps)"; Year = "2011" }
::USBSCAN:    '1b6f:7052' = @{ Name = "EJ188/EJ198 USB 3.0 Host Controller"; Vendor = "Etron"; USB = "USB 3.0 (5Gbps)"; Year = "2013" }
::USBSCAN:    # Renesas (VID: 1912)
::USBSCAN:    '1912:0014' = @{ Name = "uPD720201 USB 3.0 Host Controller"; Vendor = "Renesas"; USB = "USB 3.0 (5Gbps)"; Year = "2011" }
::USBSCAN:    '1912:0015' = @{ Name = "uPD720202 USB 3.0 Host Controller"; Vendor = "Renesas"; USB = "USB 3.0 (5Gbps)"; Year = "2012" }
::USBSCAN:}
::USBSCAN:
::USBSCAN:# =============================================================================
::USBSCAN:# ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
::USBSCAN:# =============================================================================
::USBSCAN:
::USBSCAN:function Get-ControllerInfo {
::USBSCAN:    param([string]$Vid, [string]$Did)
::USBSCAN:
::USBSCAN:    $vid = $Vid.ToLower()
::USBSCAN:    $did = $Did.ToLower()
::USBSCAN:    $key = "$vid`:$did"
::USBSCAN:
::USBSCAN:    # Intel CPU-integrated = CHIP 0
::USBSCAN:    if ($vid -eq '8086' -and $IntelCpuIntegrated.ContainsKey($did)) {
::USBSCAN:        $data = $IntelCpuIntegrated[$did]
::USBSCAN:        return @{ Type = "CPU"; ChipCount = 0; Name = $data.Name; Platform = $data.Platform; USB = $data.USB }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    # Intel Thunderbolt = CHIP 0 (прикреплён к CPU)
::USBSCAN:    if ($vid -eq '8086' -and $IntelThunderbolt.ContainsKey($did)) {
::USBSCAN:        $data = $IntelThunderbolt[$did]
::USBSCAN:        return @{ Type = "TB"; ChipCount = 0; Name = $data.Name; Platform = $data.Platform; USB = $data.USB }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    # Intel PCH = CHIP 1
::USBSCAN:    if ($vid -eq '8086' -and $IntelPch.ContainsKey($did)) {
::USBSCAN:        $data = $IntelPch[$did]
::USBSCAN:        return @{ Type = "CHIPSET"; ChipCount = 1; Name = $data.Name; Platform = $data.Platform; USB = $data.USB }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    # AMD CPU-integrated = CHIP 0
::USBSCAN:    if ($vid -eq '1022' -and $AmdCpuIntegrated.ContainsKey($did)) {
::USBSCAN:        $data = $AmdCpuIntegrated[$did]
::USBSCAN:        return @{ Type = "CPU"; ChipCount = 0; Name = $data.Name; Platform = $data.Platform; USB = $data.USB }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    # AMD Chipset = CHIP 1
::USBSCAN:    if ($vid -eq '1022' -and $AmdChipset.ContainsKey($did)) {
::USBSCAN:        $data = $AmdChipset[$did]
::USBSCAN:        return @{ Type = "CHIPSET"; ChipCount = 1; Name = $data.Name; Platform = $data.Platform; USB = $data.USB }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    # Сторонние
::USBSCAN:    if ($ThirdParty.ContainsKey($key)) {
::USBSCAN:        $data = $ThirdParty[$key]
::USBSCAN:        return @{ Type = "ADDON"; ChipCount = 1; Name = $data.Name; Platform = "PCIe Add-in"; USB = $data.USB }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    # Неизвестные сторонние вендоры
::USBSCAN:    $vendors = @{ '1b21' = 'ASMedia'; '1106' = 'VIA'; '1b73' = 'Fresco Logic'; '1912' = 'Renesas'; '1b6f' = 'Etron'; '104c' = 'Texas Instruments' }
::USBSCAN:    if ($vendors.ContainsKey($vid)) {
::USBSCAN:        return @{ Type = "ADDON"; ChipCount = 1; Name = "$($vendors[$vid]) Controller"; Platform = "PCIe Add-in"; USB = "USB 3.x" }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    # Intel неизвестный = предполагаем PCH
::USBSCAN:    if ($vid -eq '8086') {
::USBSCAN:        return @{ Type = "CHIPSET"; ChipCount = 1; Name = "Intel USB Controller"; Platform = "Unknown PCH (DID:$did)"; USB = "USB 3.x" }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    # AMD неизвестный = предполагаем chipset
::USBSCAN:    if ($vid -eq '1022') {
::USBSCAN:        return @{ Type = "CHIPSET"; ChipCount = 1; Name = "AMD USB Controller"; Platform = "Unknown Chipset (DID:$did)"; USB = "USB 3.x" }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    return @{ Type = "UNKNOWN"; ChipCount = 1; Name = "Unknown Controller"; Platform = "VID:$vid DID:$did"; USB = "?" }
::USBSCAN:}
::USBSCAN:
::USBSCAN:function Get-MsiStatus {
::USBSCAN:    param([string]$InstanceId)
::USBSCAN:
::USBSCAN:    if ($InstanceId -notmatch "^PCI\\") { return $null }
::USBSCAN:    $regPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$InstanceId\Device Parameters\Interrupt Management\MessageSignaledInterruptProperties"
::USBSCAN:
::USBSCAN:    try {
::USBSCAN:        if (Test-Path $regPath) {
::USBSCAN:            $msi = Get-ItemProperty -Path $regPath -Name "MSISupported" -ErrorAction SilentlyContinue
::USBSCAN:            if ($null -ne $msi) {
::USBSCAN:                return @{ Enabled = ($msi.MSISupported -eq 1); Status = if ($msi.MSISupported -eq 1) { "MSI" } else { "Line-based" } }
::USBSCAN:            }
::USBSCAN:        }
::USBSCAN:    } catch { }
::USBSCAN:    return @{ Enabled = $null; Status = "Неизвестно" }
::USBSCAN:}
::USBSCAN:
::USBSCAN:function Get-PowerManagement {
::USBSCAN:    param([string]$InstanceId)
::USBSCAN:
::USBSCAN:    $result = @{ SelectiveSuspend = $null; IdleEnabled = $null }
::USBSCAN:    $regPath = "HKLM:\SYSTEM\CurrentControlSet\Enum\$InstanceId\Device Parameters"
::USBSCAN:
::USBSCAN:    try {
::USBSCAN:        if (Test-Path $regPath) {
::USBSCAN:            $params = Get-ItemProperty -Path $regPath -ErrorAction SilentlyContinue
::USBSCAN:            if ($null -ne $params.SelectiveSuspendEnabled) { $result.SelectiveSuspend = ($params.SelectiveSuspendEnabled -eq 1) }
::USBSCAN:            if ($null -ne $params.EnhancedPowerManagementEnabled) { $result.IdleEnabled = ($params.EnhancedPowerManagementEnabled -eq 1) }
::USBSCAN:        }
::USBSCAN:    } catch { }
::USBSCAN:    return $result
::USBSCAN:}
::USBSCAN:
::USBSCAN:
::USBSCAN:
::USBSCAN:function Get-DriverInfo {
::USBSCAN:    param([string]$InstanceId)
::USBSCAN:
::USBSCAN:    $result = @{ Version = $null; Date = $null; Provider = $null }
::USBSCAN:    try {
::USBSCAN:        $ver = Get-PnpDeviceProperty -InstanceId $InstanceId -KeyName "DEVPKEY_Device_DriverVersion" -ErrorAction Stop
::USBSCAN:        if ($ver.Data) { $result.Version = $ver.Data }
::USBSCAN:    } catch { }
::USBSCAN:    try {
::USBSCAN:        $date = Get-PnpDeviceProperty -InstanceId $InstanceId -KeyName "DEVPKEY_Device_DriverDate" -ErrorAction Stop
::USBSCAN:        if ($date.Data) { $result.Date = $date.Data.ToString("yyyy-MM-dd") }
::USBSCAN:    } catch { }
::USBSCAN:    try {
::USBSCAN:        $prov = Get-PnpDeviceProperty -InstanceId $InstanceId -KeyName "DEVPKEY_Device_DriverProvider" -ErrorAction Stop
::USBSCAN:        if ($prov.Data) { $result.Provider = $prov.Data }
::USBSCAN:    } catch { }
::USBSCAN:    return $result
::USBSCAN:}
::USBSCAN:
::USBSCAN:function Get-DeviceChain {
::USBSCAN:    param([string]$InstanceId)
::USBSCAN:
::USBSCAN:    $result = @{
::USBSCAN:        ControllerInstanceId = ""
::USBSCAN:        ControllerVid = ""
::USBSCAN:        ControllerDid = ""
::USBSCAN:        ControllerInfo = $null
::USBSCAN:        HubCount = 0
::USBSCAN:        HubNames = @()
::USBSCAN:        ChipCount = 0
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    $currentId = $InstanceId
::USBSCAN:    $count = 0
::USBSCAN:
::USBSCAN:    while ($currentId -and $count -lt 15) {
::USBSCAN:        $count++
::USBSCAN:        $dev = Get-PnpDevice -InstanceId $currentId -ErrorAction SilentlyContinue
::USBSCAN:
::USBSCAN:        if ($currentId -match "ROOT_HUB") {
::USBSCAN:            try {
::USBSCAN:                $parent = Get-PnpDeviceProperty -InstanceId $currentId -KeyName "DEVPKEY_Device_Parent" -ErrorAction Stop
::USBSCAN:                $ctrlId = $parent.Data
::USBSCAN:
::USBSCAN:                $vid = ""; $did = ""
::USBSCAN:                if ($ctrlId -match 'VEN_([0-9A-Fa-f]{4})') { $vid = $Matches[1].ToLower() }
::USBSCAN:                if ($ctrlId -match 'DEV_([0-9A-Fa-f]{4})') { $did = $Matches[1].ToLower() }
::USBSCAN:
::USBSCAN:                $result.ControllerInstanceId = $ctrlId
::USBSCAN:                $result.ControllerVid = $vid
::USBSCAN:                $result.ControllerDid = $did
::USBSCAN:                $result.ControllerInfo = Get-ControllerInfo -Vid $vid -Did $did
::USBSCAN:                $result.ChipCount = $result.ControllerInfo.ChipCount + $result.HubCount
::USBSCAN:            } catch { }
::USBSCAN:            break
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        if ($dev -and $dev.FriendlyName -match "Hub" -and $dev.FriendlyName -notmatch "Root") {
::USBSCAN:            $result.HubCount++
::USBSCAN:            $result.HubNames += $dev.FriendlyName
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        try {
::USBSCAN:            $parent = Get-PnpDeviceProperty -InstanceId $currentId -KeyName "DEVPKEY_Device_Parent" -ErrorAction Stop
::USBSCAN:            $currentId = $parent.Data
::USBSCAN:        } catch { break }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    return $result
::USBSCAN:}
::USBSCAN:
::USBSCAN:function Get-ShortName {
::USBSCAN:    param([string]$Name, [int]$MaxLen = 30)
::USBSCAN:
::USBSCAN:    # Убираем распространённые префиксы
::USBSCAN:    $short = $Name -replace "^Razer\s+", "" -replace "^Logitech\s+", "" -replace "^SteelSeries\s+", "" -replace "^Corsair\s+", "" -replace "^HyperX\s+", ""
::USBSCAN:
::USBSCAN:    if ($short.Length -gt $MaxLen) {
::USBSCAN:        $short = $short.Substring(0, $MaxLen - 3) + "..."
::USBSCAN:    }
::USBSCAN:    return $short
::USBSCAN:}
::USBSCAN:
::USBSCAN:# =============================================================================
::USBSCAN:# СБОР ДАННЫХ
::USBSCAN:# =============================================================================
::USBSCAN:
::USBSCAN:function Update-Progress {
::USBSCAN:    param([int]$Percent, [string]$Message)
::USBSCAN:    $ESC = [char]27
::USBSCAN:    $width = 25
::USBSCAN:    $filled = [int][math]::Floor($width * $Percent / 100)
::USBSCAN:    $empty = $width - $filled
::USBSCAN:
::USBSCAN:    # Блочные символы: заполненный = # пустой = -
::USBSCAN:    $filledStr = [string]::new([char]0x2593, $filled)
::USBSCAN:    $emptyStr = [string]::new([char]0x2591, $empty)
::USBSCAN:    $bar = "$ESC[38;2;0;255;135m$filledStr$ESC[38;2;60;60;60m$emptyStr$ESC[0m"
::USBSCAN:
::USBSCAN:    Write-Host "`r  $bar $ESC[38;2;108;108;108m$Message$ESC[0m".PadRight(75) -NoNewline
::USBSCAN:}
::USBSCAN:
::USBSCAN:function Get-UsbData {
::USBSCAN:    $data = @{
::USBSCAN:        Controllers = @()
::USBSCAN:        Devices = @()
::USBSCAN:        HasChip0 = $false
::USBSCAN:        HasChip1 = $false
::USBSCAN:        Optimizations = @()
::USBSCAN:        SystemSuspend = $null
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    Update-Progress 5 "Reading USB settings..."
::USBSCAN:
::USBSCAN:    Update-Progress 15 "Scanning USB controllers..."
::USBSCAN:
::USBSCAN:    # Получение контроллеров
::USBSCAN:    $controllers = Get-PnpDevice -Class USB -Status OK -ErrorAction SilentlyContinue | Where-Object { $_.FriendlyName -match "Controller" }
::USBSCAN:
::USBSCAN:    foreach ($ctrl in $controllers) {
::USBSCAN:        $vid = ""; $did = ""
::USBSCAN:        if ($ctrl.InstanceId -match 'VEN_([0-9A-Fa-f]{4})') { $vid = $Matches[1].ToLower() }
::USBSCAN:        if ($ctrl.InstanceId -match 'DEV_([0-9A-Fa-f]{4})') { $did = $Matches[1].ToLower() }
::USBSCAN:
::USBSCAN:        $info = Get-ControllerInfo -Vid $vid -Did $did
::USBSCAN:        $msi = Get-MsiStatus -InstanceId $ctrl.InstanceId
::USBSCAN:        $power = Get-PowerManagement -InstanceId $ctrl.InstanceId
::USBSCAN:        $driver = Get-DriverInfo -InstanceId $ctrl.InstanceId
::USBSCAN:
::USBSCAN:        $ctrlData = @{
::USBSCAN:            InstanceId = $ctrl.InstanceId
::USBSCAN:            FriendlyName = $ctrl.FriendlyName
::USBSCAN:            Vid = $vid
::USBSCAN:            Did = $did
::USBSCAN:            Info = $info
::USBSCAN:            Msi = $msi
::USBSCAN:            Power = $power
::USBSCAN:            Driver = $driver
::USBSCAN:            Devices = @()
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        $data.Controllers += $ctrlData
::USBSCAN:
::USBSCAN:        if ($info.ChipCount -eq 0) { $data.HasChip0 = $true }
::USBSCAN:        else { $data.HasChip1 = $true }
::USBSCAN:
::USBSCAN:        # Отслеживание возможностей оптимизации
::USBSCAN:        if ($msi -and $msi.Enabled -eq $false) {
::USBSCAN:            $data.Optimizations += @{ Type = "MSI"; Controller = $ctrl.InstanceId; Name = $info.Name; Desc = "Включить MSI-прерывания" }
::USBSCAN:        }
::USBSCAN:        if ($power.SelectiveSuspend -eq $true) {
::USBSCAN:            $data.Optimizations += @{ Type = "Suspend"; Controller = $ctrl.InstanceId; Name = $info.Name; Desc = "Отключить выборочную приостановку (для устройства)" }
::USBSCAN:        }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    Update-Progress 30 "Finding input devices..."
::USBSCAN:
::USBSCAN:    # Получение HID-устройств (USB class 0x03) + Xbox-контроллеры
::USBSCAN:    # USB Class 03 = Human Interface Device (клавиатуры, мыши, геймпады и т.д.)
::USBSCAN:    $inputDevices = @()
::USBSCAN:
::USBSCAN:    # Метод 1: USB-устройства с HID-классом (Class_03)
::USBSCAN:    $usbDevices = Get-PnpDevice -Status OK -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -match "^USB\\" }
::USBSCAN:    foreach ($dev in $usbDevices) {
::USBSCAN:        try {
::USBSCAN:            $compatIds = (Get-PnpDeviceProperty -InstanceId $dev.InstanceId -KeyName "DEVPKEY_Device_CompatibleIds" -ErrorAction SilentlyContinue).Data
::USBSCAN:            if ($compatIds -match "Class_03") {
::USBSCAN:                $inputDevices += $dev
::USBSCAN:            }
::USBSCAN:        } catch {}
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    # Метод 2: Xbox-специфичные классы (обрабатываются Windows особо)
::USBSCAN:    $xboxDevices = Get-PnpDevice -Class "XboxComposite", "XnaComposite", "XUSBClass" -Status OK -ErrorAction SilentlyContinue
::USBSCAN:    if ($xboxDevices) { $inputDevices += $xboxDevices }
::USBSCAN:
::USBSCAN:    # Удаление дубликатов по InstanceId
::USBSCAN:    $inputDevices = $inputDevices | Sort-Object InstanceId -Unique
::USBSCAN:
::USBSCAN:    $devCount = 0
::USBSCAN:    $totalDevs = [math]::Max(1, @($inputDevices).Count)
::USBSCAN:
::USBSCAN:    foreach ($device in $inputDevices) {
::USBSCAN:        $devCount++
::USBSCAN:        # Прогресс от 30% до 95%
::USBSCAN:        $pct = 30 + [int](($devCount / $totalDevs) * 65)
::USBSCAN:        if ($devCount % 2 -eq 0) { Update-Progress $pct "Tracing device $devCount of $totalDevs..." }
::USBSCAN:
::USBSCAN:        $instanceId = $device.InstanceId
::USBSCAN:        $usbParent = $instanceId
::USBSCAN:
::USBSCAN:        if ($instanceId -match "^HID\\") {
::USBSCAN:            try {
::USBSCAN:                $parent = Get-PnpDeviceProperty -InstanceId $instanceId -KeyName "DEVPKEY_Device_Parent" -ErrorAction Stop
::USBSCAN:                $usbParent = $parent.Data
::USBSCAN:            } catch { continue }
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        $chain = Get-DeviceChain -InstanceId $usbParent
::USBSCAN:        if (-not $chain.ControllerInfo) { continue }
::USBSCAN:
::USBSCAN:        # Получение VID/PID
::USBSCAN:        $devVid = "????"; $devPid = "????"
::USBSCAN:        if ($usbParent -match "VID_([0-9A-F]{4})") { $devVid = $matches[1] }
::USBSCAN:        if ($usbParent -match "PID_([0-9A-F]{4})") { $devPid = $matches[1] }
::USBSCAN:
::USBSCAN:        # Получение строки продукта USB (лучше, чем общие имена Windows)
::USBSCAN:        $devName = $device.FriendlyName
::USBSCAN:        try {
::USBSCAN:            $busDesc = (Get-PnpDeviceProperty -InstanceId $usbParent -KeyName "DEVPKEY_Device_BusReportedDeviceDesc" -ErrorAction SilentlyContinue).Data
::USBSCAN:            if ($busDesc -and $busDesc.Trim()) { $devName = $busDesc.Trim() }
::USBSCAN:        } catch {}
::USBSCAN:
::USBSCAN:        $devData = @{
::USBSCAN:            Name = $devName
::USBSCAN:            ShortName = Get-ShortName -Name $devName
::USBSCAN:            Vid = $devVid
::USBSCAN:            Pid = $devPid
::USBSCAN:            InstanceId = $usbParent
::USBSCAN:            Chain = $chain
::USBSCAN:            ChipCount = $chain.ChipCount
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        # Пропуск дубликатов (один и тот же VID+PID = одно физическое device, несколько интерфейсов)
::USBSCAN:        $devKey = "$devVid`:$devPid"
::USBSCAN:        $existing = $data.Devices | Where-Object { "$($_.Vid):$($_.Pid)" -eq $devKey }
::USBSCAN:        if ($existing) { continue }
::USBSCAN:
::USBSCAN:        $data.Devices += $devData
::USBSCAN:
::USBSCAN:        # Добавление в список устройств контроллера
::USBSCAN:        foreach ($ctrl in $data.Controllers) {
::USBSCAN:            if ($ctrl.InstanceId -eq $chain.ControllerInstanceId) {
::USBSCAN:                $ctrl.Devices += $devData
::USBSCAN:                break
::USBSCAN:            }
::USBSCAN:        }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    return $data
::USBSCAN:}
::USBSCAN:
::USBSCAN:# =============================================================================
::USBSCAN:# ФУНКЦИИ ОТОБРАЖЕНИЯ
::USBSCAN:# =============================================================================
::USBSCAN:
::USBSCAN:function Show-Tree {
::USBSCAN:    param($Data)
::USBSCAN:
::USBSCAN:    $ESC = [char]27
::USBSCAN:    # Палитра TrueColor
::USBSCAN:    $Mint = "$ESC[38;2;0;255;135m"        # 0 hop — лучший
::USBSCAN:    $Orange = "$ESC[38;2;255;179;71m"     # 1 hop — нормально
::USBSCAN:    $Coral = "$ESC[38;2;255;107;107m"     # 2+ hopов — медленно
::USBSCAN:    $Dim = "$ESC[38;2;108;108;108m"
::USBSCAN:    $White = "$ESC[97m"
::USBSCAN:    $Reset = "$ESC[0m"
::USBSCAN:    $Bold = "$ESC[1m"
::USBSCAN:
::USBSCAN:    # Группировка устройств по количеству hopов МЕЖДУ deviceм и CPU
::USBSCAN:    $chip0Devs = @($Data.Devices | Where-Object { $_.ChipCount -eq 0 })  # Напрямую к CPU = 0 hop между
::USBSCAN:    $chip1Devs = @($Data.Devices | Where-Object { $_.ChipCount -eq 1 })  # Через hopсет = 1 hop между
::USBSCAN:    $chip2Devs = @($Data.Devices | Where-Object { $_.ChipCount -ge 2 })  # Через хаб = 2+ hopов между
::USBSCAN:
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host "  ${Dim}Controller hops between the device and CPU. More hops may add latency.${Reset}"
::USBSCAN:    Write-Host ""
::USBSCAN:
::USBSCAN:    # Визуальная легенда пути hopов — что находится МЕЖДУ deviceм и CPU
::USBSCAN:    Write-Host "  ${Mint}${Bold}0 HOPS${Reset}  device ${Mint}---${Reset} [CPU]"
::USBSCAN:    Write-Host "  ${Orange}${Bold}1 HOP${Reset}    device -${Orange}[CHIPSET]${Reset}- [CPU]"
::USBSCAN:    Write-Host "  ${Coral}${Bold}2 HOPS${Reset}   device -${Coral}[HUB]${Reset}-[CHIPSET]- [CPU]"
::USBSCAN:    Write-Host ""
::USBSCAN:
::USBSCAN:    Write-Host "  ${Dim}=============================================================${Reset}"
::USBSCAN:    Write-Host ""
::USBSCAN:
::USBSCAN:    if ($Data.Devices.Count -eq 0) {
::USBSCAN:        Write-Host "  ${Dim}No USB input devices detected${Reset}"
::USBSCAN:    } else {
::USBSCAN:        # Предупреждение, если нет прямого USB от CPU
::USBSCAN:        if (-not $Data.HasChip0) {
::USBSCAN:            Write-Host "  ${Orange}! No CPU-integrated USB controller was identified${Reset}"
::USBSCAN:            Write-Host "  ${Dim}  1 hop — best available path identified${Reset}"
::USBSCAN:            Write-Host ""
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        # 0 HOPS — directly to CPU (лучший)
::USBSCAN:        if ($chip0Devs.Count -gt 0) {
::USBSCAN:            Write-Host "  ${Mint}0 hop${Reset} ${Dim}— directly to CPU${Reset}"
::USBSCAN:            $count = $chip0Devs.Count
::USBSCAN:            $i = 0
::USBSCAN:            foreach ($dev in $chip0Devs) {
::USBSCAN:                $i++
::USBSCAN:                $branch = if ($i -eq $count) { "'-" } else { "|-" }
::USBSCAN:                Write-Host "    ${Dim}$branch${Reset} ${Mint}$($dev.Name)${Reset}"
::USBSCAN:            }
::USBSCAN:            Write-Host ""
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        # 1 HOP — through chipset
::USBSCAN:        if ($chip1Devs.Count -gt 0) {
::USBSCAN:            Write-Host "  ${Orange}1 hop${Reset} ${Dim}— through chipset${Reset}"
::USBSCAN:            $count = $chip1Devs.Count
::USBSCAN:            $i = 0
::USBSCAN:            foreach ($dev in $chip1Devs) {
::USBSCAN:                $i++
::USBSCAN:                $branch = if ($i -eq $count) { "'-" } else { "|-" }
::USBSCAN:                Write-Host "    ${Dim}$branch${Reset} ${Orange}$($dev.Name)${Reset}"
::USBSCAN:            }
::USBSCAN:            Write-Host ""
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        # 2+ HOPS — through a hub (самый медленный)
::USBSCAN:        if ($chip2Devs.Count -gt 0) {
::USBSCAN:            Write-Host "  ${Coral}2+ hop${Reset} ${Dim}— through a hub${Reset}"
::USBSCAN:            $count = $chip2Devs.Count
::USBSCAN:            $i = 0
::USBSCAN:            foreach ($dev in $chip2Devs) {
::USBSCAN:                $i++
::USBSCAN:                $branch = if ($i -eq $count) { "'-" } else { "|-" }
::USBSCAN:                Write-Host "    ${Dim}$branch${Reset} ${Coral}$($dev.Name)${Reset}"
::USBSCAN:            }
::USBSCAN:            Write-Host ""
::USBSCAN:        }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    Write-Host "  ${Dim}=============================================================${Reset}"
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host "  ${Dim}Reconnect the device to another physical port and scan again to compare paths.${Reset}"
::USBSCAN:    Write-Host ""
::USBSCAN:}
::USBSCAN:
::USBSCAN:function Show-FullAnalysis {
::USBSCAN:    param($Data)
::USBSCAN:
::USBSCAN:    $ESC = [char]27
::USBSCAN:    # Палитра TrueColor (как в Show-Tree)
::USBSCAN:    $Mint = "$ESC[38;2;0;255;135m"        # CHIP 0 — мятный зелёный
::USBSCAN:    $Orange = "$ESC[38;2;255;179;71m"     # CHIP 1 — мягкий оранжевый
::USBSCAN:    $Coral = "$ESC[38;2;255;107;107m"     # CHIP 2+ — коралловый красный
::USBSCAN:    $Sky = "$ESC[38;2;135;206;235m"       # Заголовки — небесно-голубой
::USBSCAN:    $Dim = "$ESC[38;2;108;108;108m"       # Приглушённый текст
::USBSCAN:    $Border = "$ESC[38;2;74;74;74m"       # Рамки
::USBSCAN:    $White = "$ESC[97m"
::USBSCAN:    $Reset = "$ESC[0m"
::USBSCAN:    $Bold = "$ESC[1m"
::USBSCAN:
::USBSCAN:    # Контроллеры
::USBSCAN:    Write-Host "  ${White}${Bold}CONTROLLERS${Reset}"
::USBSCAN:    Write-Host "  ${Border}---------------------------------------------------------------------${Reset}"
::USBSCAN:
::USBSCAN:    # Сортировка контроллеров — CHIP 0 первыми
::USBSCAN:    $sortedControllers = $Data.Controllers | Sort-Object { [int]$_.Info.ChipCount }
::USBSCAN:
::USBSCAN:    foreach ($ctrl in $sortedControllers) {
::USBSCAN:        $info = $ctrl.Info
::USBSCAN:        $chipColor = switch ($info.ChipCount) {
::USBSCAN:            0 { $Mint }
::USBSCAN:            1 { $Orange }
::USBSCAN:            default { $Coral }
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        # Понятная метка для каждого уровня hopов
::USBSCAN:        $chipLabel = switch ($info.ChipCount) {
::USBSCAN:            0 { "CHIP 0 — CPU-INTEGRATED" }
::USBSCAN:            1 { "CHIP 1 — CHIPSET" }
::USBSCAN:            default { "CHIP $($info.ChipCount) — HUB" }
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        Write-Host ""
::USBSCAN:        Write-Host "  ${chipColor}$chipLabel${Reset}"
::USBSCAN:        Write-Host "      $($info.Name)"
::USBSCAN:        Write-Host "      ${Dim}VID:$($ctrl.Vid) DID:$($ctrl.Did) | $($info.Platform)${Reset}"
::USBSCAN:
::USBSCAN:        # Статус MSI
::USBSCAN:        if ($ctrl.Msi) {
::USBSCAN:            Write-Host "      IRQ: " -NoNewline
::USBSCAN:            if ($ctrl.Msi.Enabled -eq $true) {
::USBSCAN:                Write-Host "${Mint}MSI${Reset} ${Dim}(low-latency interrupts)${Reset}"
::USBSCAN:            } elseif ($ctrl.Msi.Enabled -eq $false) {
::USBSCAN:                Write-Host "${Coral}Line-based${Reset} ${Dim}(higher latency)${Reset}"
::USBSCAN:            } else {
::USBSCAN:                Write-Host "${Dim}$($ctrl.Msi.Status)${Reset}"
::USBSCAN:            }
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        # Управление питанием
::USBSCAN:        if ($ctrl.Power.SelectiveSuspend -eq $true) {
::USBSCAN:            Write-Host "      ${Orange}! Selective suspend is ENABLED${Reset} ${Dim}(may affect latency)${Reset}"
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        # Устройства на этом контроллере
::USBSCAN:        if ($ctrl.Devices.Count -gt 0) {
::USBSCAN:            Write-Host "      ${Dim}Devices:${Reset}"
::USBSCAN:            $count = $ctrl.Devices.Count
::USBSCAN:            $i = 0
::USBSCAN:            foreach ($dev in $ctrl.Devices) {
::USBSCAN:                $i++
::USBSCAN:                $branch = if ($i -eq $count) { "'-" } else { "|-" }
::USBSCAN:                $hubInfo = if ($dev.Chain.HubCount -gt 0) { " ${Coral}(+ hub)${Reset}" } else { "" }
::USBSCAN:                Write-Host "        ${Dim}$branch${Reset} $($dev.Name)$hubInfo"
::USBSCAN:            }
::USBSCAN:        }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    # Детали устройств ввода
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host "  ${White}${Bold}INPUT DEVICES${Reset}"
::USBSCAN:    Write-Host "  ${Border}---------------------------------------------------------------------${Reset}"
::USBSCAN:
::USBSCAN:    # Сортировка по количеству hopов (ближайшие к CPU первыми)
::USBSCAN:    $sortedDevices = $Data.Devices | Sort-Object { [int]$_.ChipCount }
::USBSCAN:
::USBSCAN:    foreach ($dev in $sortedDevices) {
::USBSCAN:        $chipColor = switch ($dev.ChipCount) {
::USBSCAN:            0 { $Mint }
::USBSCAN:            1 { $Orange }
::USBSCAN:            default { $Coral }
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        # Метка hopа с описанием
::USBSCAN:        $chipLabel = switch ($dev.ChipCount) {
::USBSCAN:            0 { "CHIP 0 — CPU" }
::USBSCAN:            1 { "CHIP 1 — CHIPSET" }
::USBSCAN:            2 { "CHIP 2 — HUB" }
::USBSCAN:            default { "CHIP $($dev.ChipCount) — HUB" }
::USBSCAN:        }
::USBSCAN:
::USBSCAN:        Write-Host ""
::USBSCAN:        Write-Host "  ${White}$($dev.Name)${Reset}"
::USBSCAN:        Write-Host "      ${Dim}VID:$($dev.Vid) PID:$($dev.Pid)${Reset}"
::USBSCAN:        Write-Host "      ${chipColor}${chipLabel}${Reset}"
::USBSCAN:
::USBSCAN:        if ($dev.Chain.HubNames.Count -gt 0) {
::USBSCAN:            Write-Host "      ${Dim}Hubs: $($dev.Chain.HubNames -join " -> ")${Reset}"
::USBSCAN:        }
::USBSCAN:    }
::USBSCAN:
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host "  ${Border}=====================================================================${Reset}"
::USBSCAN:    Write-Host ""
::USBSCAN:}
::USBSCAN:
::USBSCAN:
::USBSCAN:
::USBSCAN:
::USBSCAN:
::USBSCAN:# =============================================================================
::USBSCAN:# ГЛАВНАЯ ЧАСТЬ
::USBSCAN:# =============================================================================
::USBSCAN:
::USBSCAN:try {
::USBSCAN:    Clear-Host
::USBSCAN:
::USBSCAN:    $ESC = [char]27
::USBSCAN:    $Mint = "$ESC[38;2;0;255;135m"
::USBSCAN:    $Sky = "$ESC[38;2;135;206;235m"
::USBSCAN:    $Orange = "$ESC[38;2;255;179;71m"
::USBSCAN:    $Dim = "$ESC[38;2;108;108;108m"
::USBSCAN:    $White = "$ESC[97m"
::USBSCAN:    $Bold = "$ESC[1m"
::USBSCAN:    $Reset = "$ESC[0m"
::USBSCAN:
::USBSCAN:    # ========== ШАПКА ==========
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host "  $Sky$Bold╔══════════════════════════════════════════════════════════════════╗$Reset"
::USBSCAN:    Write-Host "  $Sky$Bold║$Reset          $White$BoldUSB PORT TOPOLOGY SCAN$Reset                       $Sky$Bold║$Reset"
::USBSCAN:    Write-Host "  $Sky$Bold╠══════════════════════════════════════════════════════════════════╣$Reset"
::USBSCAN:    Write-Host "  $Sky$Bold║$Reset                                                                  $Sky$Bold║$Reset"
::USBSCAN:    Write-Host "  $Sky$Bold║$Reset                                                                  $Sky$Bold║$Reset"
::USBSCAN:    Write-Host "  $Sky$Bold║$Reset                                                                  $Sky$Bold║$Reset"
::USBSCAN:    Write-Host "  $Sky$Bold║$Reset                                                                  $Sky$Bold║$Reset"
::USBSCAN:    Write-Host "  $Sky$Bold╚══════════════════════════════════════════════════════════════════╝$Reset"
::USBSCAN:    Write-Host ""
::USBSCAN:
::USBSCAN:    # Сбор данных (статус обновляется в Get-UsbData)
::USBSCAN:    $data = Get-UsbData
::USBSCAN:
::USBSCAN:    # Очистить строку статуса и показать готовность
::USBSCAN:    Write-Host "`r$(' ' * 100)" -NoNewline
::USBSCAN:    Write-Host "`r  $Mint[OK]$Reset $Dim Scan complete$Reset"
::USBSCAN:    Start-Sleep -Milliseconds 150
::USBSCAN:
::USBSCAN:    # Показать дерево
::USBSCAN:    Show-Tree -Data $data
::USBSCAN:
::USBSCAN:    # Показать полный анализ
::USBSCAN:    Show-FullAnalysis -Data $data
::USBSCAN:    Write-Host 'Controller labels are inferred from hardware IDs; unsupported IDs may be estimates.' -ForegroundColor DarkGray
::USBSCAN:    Write-Host 'The scan reports controller topology, not a guaranteed physical socket mapping.' -ForegroundColor DarkGray
::USBSCAN:    Write-Host 'This is not a latency benchmark.' -ForegroundColor DarkGray
::USBSCAN:
::USBSCAN:    # Показать оптимизации
::USBSCAN:    # ========== ПОДВАЛ ==========
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host "  $Sky$Bold═══════════════════════════════════════════════════════════════════$Reset"
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host "  $Sky$Bold═══════════════════════════════════════════════════════════════════$Reset"
::USBSCAN:    Write-Host ""
::USBSCAN:}
::USBSCAN:catch {
::USBSCAN:    Write-Host ""
::USBSCAN:    Write-Host "  [ERROR] $($_.Exception.Message)" -ForegroundColor Red
::USBSCAN:    Write-Host "  $($_.ScriptStackTrace)" -ForegroundColor DarkGray
::USBSCAN:    Write-Host ""
::USBSCAN:}
::USBSCAN:
::USBSCAN:Write-Host "  Press Enter to return to the main menu..." -ForegroundColor DarkGray
::USBSCAN:Read-Host | Out-Null
::USBSCAN:

::REPAIR:$ErrorActionPreference = 'Stop'
::REPAIR:function Invoke-RepairStep {
::REPAIR:    param([string]$Name, [string]$FilePath, [string[]]$Arguments)
::REPAIR:    if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) { throw "Command not found: $FilePath" }
::REPAIR:    Write-Host "`n=== $Name ===" -ForegroundColor Cyan
::REPAIR:    # Windows PowerShell treats native stderr as ErrorRecords; preserve it without aborting the pipeline.
::REPAIR:    $ErrorActionPreference = 'Continue'
::REPAIR:    $encoding = [Console]::OutputEncoding
::REPAIR:    try {
::REPAIR:        # SFC writes UTF-16LE when redirected, unlike the other repair commands.
::REPAIR:        if ([IO.Path]::GetFileName($FilePath) -ieq 'sfc.exe') { [Console]::OutputEncoding = [Text.Encoding]::Unicode }
::REPAIR:        & $FilePath @Arguments 2>&1 | ForEach-Object { Write-Host $_ }
::REPAIR:        $code = $LASTEXITCODE
::REPAIR:    } catch {
::REPAIR:        throw ('Cannot start ' + [IO.Path]::GetFileName($FilePath) + ': ' + $_.Exception.GetBaseException().Message)
::REPAIR:    } finally { [Console]::OutputEncoding = $encoding }
::REPAIR:    Write-Host "Exit code: $code"
::REPAIR:    return $code
::REPAIR:}
::REPAIR:$needsAttention = $false
::REPAIR:try {
::REPAIR:    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
::REPAIR:    $principal = New-Object Security.Principal.WindowsPrincipal($identity)
::REPAIR:    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Administrator privileges are required.' }
::REPAIR:    $system = Join-Path $env:SystemRoot 'System32'
::REPAIR:    try {
::REPAIR:        $volumes = @(Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction Stop | Where-Object FileSystem -eq 'NTFS')
::REPAIR:        if (-not $volumes.Count) { Write-Warning 'No fixed NTFS volumes found.'; $needsAttention = $true }
::REPAIR:        foreach ($volume in $volumes) {
::REPAIR:            $code = Invoke-RepairStep -Name ('CHKDSK ' + $volume.DeviceID) -FilePath (Join-Path $system 'chkdsk.exe') -Arguments @($volume.DeviceID, '/scan')
::REPAIR:            if ($code -notin @(0, 1)) { Write-Warning 'Disk check needs review. No offline repair or restart was scheduled.'; $needsAttention = $true }
::REPAIR:        }
::REPAIR:    } catch {
::REPAIR:        Write-Warning ('Disk scan failed: ' + $_.Exception.Message)
::REPAIR:        Write-Host 'Disk checks were not completed. Continuing with DISM and SFC; no permissions or security settings were changed.'
::REPAIR:        $needsAttention = $true
::REPAIR:    }
::REPAIR:    $code = Invoke-RepairStep -Name 'DISM image repair' -FilePath (Join-Path $system 'dism.exe') -Arguments @('/Online', '/Cleanup-Image', '/RestoreHealth')
::REPAIR:    if ($code -eq 3010) {
::REPAIR:        Write-Warning 'DISM requests a restart. Restart manually and run repair again.'
::REPAIR:        $needsAttention = $true
::REPAIR:    } else {
::REPAIR:        if ($code -ne 0) { Write-Warning 'DISM failed. Review the error above; SFC will still run.'; $needsAttention = $true }
::REPAIR:        $code = Invoke-RepairStep -Name 'SFC system file repair' -FilePath (Join-Path $system 'sfc.exe') -Arguments @('/scannow')
::REPAIR:        if ($code -ne 0) { $needsAttention = $true }
::REPAIR:        Write-Host 'Read the SFC result above: an exit code alone does not prove all corruption was repaired.'
::REPAIR:    }
::REPAIR:    Write-Host "`nCommands finished. Review their results; this is not a guarantee that Windows is healthy."
::REPAIR:} catch {
::REPAIR:    Write-Host ('[ERROR] ' + $_.Exception.Message) -ForegroundColor Red
::REPAIR:    $needsAttention = $true
::REPAIR:}
::REPAIR:if ($needsAttention) { exit 1 }
::REPAIR:exit 0
