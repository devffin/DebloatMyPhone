@echo off
setlocal

:: DebloatMyPhone version w0014
:: (c) devffin 2026

title DebloatMyPhone w0014
cd /d "%temp%"

set "adbDir=androSDK"
set "adbDown=https://dl.google.com/android/repository/platform-tools-latest-windows.zip"
set "adbZip=androSDK.zip"
set "finalDir=C:\ADB"
set "ver=w0014"

echo.
echo [ SETUP ] Checking ADB...
where adb >nul 2>&1
if errorlevel 1 (
    echo [ SETUP ] ADB not found. Installing platform-tools...
    curl -fL --retry 2 -o "%adbZip%" "%adbDown%"
    if errorlevel 1 (
        echo [ ERROR ] Failed to download ADB. [ERR 2]
        pause
        exit /b 2
    )
    powershell -NoProfile -Command "Expand-Archive -LiteralPath '%adbZip%' -DestinationPath '%adbDir%' -Force"
    if errorlevel 1 (
        echo [ ERROR ] Failed to extract ADB. [ERR 3]
        pause
        exit /b 3
    )
    if not exist "%finalDir%" mkdir "%finalDir%"
    if errorlevel 1 (
        echo [ ERROR ] Failed to create ADB directory. [ERR 4]
        pause
        exit /b 4
    )
    xcopy "%adbDir%\platform-tools\*" "%finalDir%\" /E /I /Y >nul
    if errorlevel 1 (
        echo [ ERROR ] Failed to copy ADB files. [ERR 5]
        pause
        exit /b 5
    )
    set "PATH=%finalDir%;%PATH%"
    del "%adbZip%" >nul 2>&1
    rmdir /s /q "%adbDir%" >nul 2>&1
    echo [ OK ] ADB installed for this run.
    echo        Add %finalDir% to PATH manually if you want to use it later.
)

where adb >nul 2>&1
if errorlevel 1 (
    echo [ ERROR ] ADB is still unavailable. [ERR 6]
    pause
    exit /b 6
)

:Menu
cls
echo.
echo +==============================================================+
echo ^|                     DEBLOAT MY PHONE                         ^|
echo ^|                         %ver%                                ^|
echo +==============================================================+
echo.
echo  DEVICE TOOLS
echo  --------------------------------------------------------------
echo  [1] Remove all curated optional apps
echo  [2] Google apps                 [3] Xiaomi apps
echo  [4] Samsung apps                [5] Other optional apps
echo  [6] Choose apps individually
echo.
echo  MANAGEMENT
echo  --------------------------------------------------------------
echo  [7] Install FOSS alternatives
echo  [8] Restore an app by package name
echo  [9] Show connected devices
echo  [10] Exit
echo.
echo  --------------------------------------------------------------
echo  Changes apply to Android user 0. Review each list carefully.
echo.
set "choice="
set /p "choice=  Select an option [1-10]: "

if "%choice%"=="1" goto DebloatAll
if "%choice%"=="2" goto GoogleApps
if "%choice%"=="3" goto XiaomiApps
if "%choice%"=="4" goto SamsungApps
if "%choice%"=="5" goto OtherApps
if "%choice%"=="6" goto SelectApps
if "%choice%"=="7" goto FossMenu
if "%choice%"=="8" goto RestoreSpecific
if "%choice%"=="9" goto ListDevices
if "%choice%"=="10" exit /b 0
goto Menu

:DebloatAll
call :Confirm "This applies every curated Google, Xiaomi, Samsung and optional-app package below."
if errorlevel 1 goto Menu
call :ChooseDevice
if errorlevel 1 goto Menu
call :GoogleList
call :XiaomiList
call :SamsungList
call :OtherList
call :Finished
goto Menu

:GoogleApps
call :Confirm "This removes only selected optional Google apps. Play Services, Play Store, Messages and Phone are excluded."
if errorlevel 1 goto Menu
call :ChooseDevice
if errorlevel 1 goto Menu
call :GoogleList
call :Finished
goto Menu

:XiaomiApps
call :Confirm "Some Xiaomi apps provide vendor features. Only the listed optional packages will be removed."
if errorlevel 1 goto Menu
call :ChooseDevice
if errorlevel 1 goto Menu
call :XiaomiList
call :Finished
goto Menu

:SamsungApps
call :Confirm "Some Samsung apps provide vendor features. Only the listed optional packages will be removed."
if errorlevel 1 goto Menu
call :ChooseDevice
if errorlevel 1 goto Menu
call :SamsungList
call :Finished
goto Menu

:OtherApps
call :Confirm "Only the listed optional third-party apps will be removed."
if errorlevel 1 goto Menu
call :ChooseDevice
if errorlevel 1 goto Menu
call :OtherList
call :Finished
goto Menu

:SelectApps
call :Confirm "Each installed optional app will be shown separately. Choose Y to remove it or N to keep it."
if errorlevel 1 goto Menu
call :ChooseDevice
if errorlevel 1 goto Menu
set "selectMode=1"
call :GoogleList
call :XiaomiList
call :SamsungList
call :OtherList
set "selectMode="
call :Finished
goto Menu

:FossMenu
call :Confirm "Install selected FOSS apps from the official F-Droid repository over HTTPS."
if errorlevel 1 goto Menu
call :ChooseDevice
if errorlevel 1 goto Menu
echo.
echo  FOSS ALTERNATIVES
echo  --------------------------------------------------------------
echo  [1] Install F-Droid
echo  [2] Install Open Camera
echo  [3] Choose from more FOSS alternatives
echo  [4] Back
echo.
set "fossChoice="
set /p "fossChoice=  Select an option [1-4]: "
if "%fossChoice%"=="1" call :InstallFossPackage org.fdroid.fdroid "F-Droid"
if "%fossChoice%"=="2" call :InstallFossPackage net.sourceforge.opencamera "Open Camera"
if "%fossChoice%"=="3" call :FossAlternatives
if "%fossChoice%"=="4" goto Menu
if not "%fossChoice%"=="1" if not "%fossChoice%"=="2" if not "%fossChoice%"=="3" goto Menu
call :Finished
goto Menu

:FossAlternatives
echo.
echo  MORE FOSS ALTERNATIVES
echo  --------------------------------------------------------------
echo  Answer Y to install an app or N to skip it.
echo  Some apps need an account or compatible service to be useful.
echo.
call :OfferFossPackage org.mozilla.fennec_fdroid "Fennec F-Droid" "Open-source web browser"
call :OfferFossPackage app.organicmaps "Organic Maps" "Offline maps and navigation"
call :OfferFossPackage org.fossify.gallery "Fossify Gallery" "Local photo and video gallery"
call :OfferFossPackage com.fsck.k9 "K-9 Mail" "Email client; configure your mail account"
call :OfferFossPackage org.fossify.notes "Fossify Notes" "Local notes app"
call :OfferFossPackage org.fossify.calendar "Fossify Calendar" "Calendar app"
call :OfferFossPackage org.schabi.newpipe "NewPipe" "Alternative front-end for online video"
call :OfferFossPackage org.jitsi.meet "Jitsi Meet" "Video meetings; requires a compatible service"
call :OfferFossPackage org.fossify.filemanager "Fossify File Manager" "Manage local files"
call :OfferFossPackage org.fossify.musicplayer "Fossify Music Player" "Play local music files"
call :OfferFossPackage com.nextcloud.client "Nextcloud" "File sync; requires a Nextcloud server/account"
call :OfferFossPackage de.danoeh.antennapod "AntennaPod" "Podcast player"
exit /b 0

:RestoreSpecific
call :ChooseDevice
if errorlevel 1 goto Menu
echo.
echo  RESTORE APP
echo  --------------------------------------------------------------
echo  Enter the exact package name, e.g. com.google.android.apps.photos.
echo  Play Services, Play Store, Messages and Phone are not modified.
set "package="
set /p "package=  Package name (blank to cancel): "
if not defined package goto Menu
powershell -NoProfile -Command "if ($env:package -notmatch '^[A-Za-z0-9_]+(\.[A-Za-z0-9_]+)+$') { exit 1 }"
if errorlevel 1 (
    echo [ ERROR ] Invalid package name.
    pause
    goto Menu
)
call :RestorePackage "%package%"
call :Finished
goto Menu

:ListDevices
echo.
echo  CONNECTED DEVICES
echo  --------------------------------------------------------------
adb devices
echo.
pause
goto Menu

:GoogleList
echo.
echo  GOOGLE - optional apps
echo  --------------------------------------------------------------
call :RemovePackage com.google.android.googlequicksearchbox "Google app"
call :RemovePackage com.android.chrome "Chrome"
call :RemovePackage com.google.android.apps.docs "Google Drive"
call :RemovePackage com.google.android.apps.photos "Google Photos"
call :RemovePackage com.google.android.apps.maps "Google Maps"
call :RemovePackage com.google.android.gm "Gmail"
call :RemovePackage com.google.android.youtube "YouTube"
call :RemovePackage com.google.android.apps.youtube.music "YouTube Music"
call :RemovePackage com.google.android.videos "Google TV"
call :RemovePackage com.google.android.keep "Google Keep"
call :RemovePackage com.google.android.apps.tachyon "Google Meet"
call :RemovePackage com.google.android.apps.subscriptions.red "Google One"
exit /b

:XiaomiList
echo.
echo  XIAOMI - optional apps; availability varies by model and region
echo  --------------------------------------------------------------
call :RemovePackage com.miui.analytics "MIUI Analytics"
call :RemovePackage com.miui.msa.global "MSA ads service"
call :RemovePackage com.xiaomi.mipicks "GetApps"
call :RemovePackage com.mi.globalbrowser "Mi Browser"
call :RemovePackage com.miui.player "Mi Music"
call :RemovePackage com.miui.video "Mi Video"
call :RemovePackage com.miui.notes "Mi Notes"
call :RemovePackage com.miui.weather2 "Weather"
call :RemovePackage com.miui.android.fashiongallery "Wallpaper Carousel"
call :RemovePackage com.miui.yellowpage "Yellow Pages"
call :RemovePackage com.xiaomi.glgm "Game Center"
call :RemovePackage com.miui.bugreport "Feedback"
exit /b

:SamsungList
echo.
echo  SAMSUNG - optional apps; availability varies by model and region
echo  --------------------------------------------------------------
call :RemovePackage com.samsung.android.bixby.agent "Bixby"
call :RemovePackage com.samsung.android.bixby.wakeup "Bixby Voice Wake-up"
call :RemovePackage com.samsung.android.app.spage "Samsung Free"
call :RemovePackage com.samsung.android.samsungglobalgoals "Samsung Global Goals"
call :RemovePackage com.samsung.android.voc "Samsung Members"
call :RemovePackage com.samsung.android.kidsinstaller "Samsung Kids"
call :RemovePackage com.samsung.android.arzone "AR Zone"
call :RemovePackage com.samsung.android.app.tips "Samsung Tips"
call :RemovePackage com.samsung.android.game.gamehome "Game Launcher"
call :RemovePackage com.samsung.android.game.gametools "Game Booster"
call :RemovePackage com.samsung.android.app.sbrowser "Samsung Internet"
call :RemovePackage com.sec.android.app.samsungapps "Galaxy Store"
exit /b

:OtherList
echo.
echo  OTHER - optional third-party apps
echo  --------------------------------------------------------------
call :RemovePackage com.facebook.katana "Facebook"
call :RemovePackage com.facebook.services "Facebook Services"
call :RemovePackage com.facebook.system "Facebook App Installer"
call :RemovePackage com.netflix.mediaclient "Netflix"
call :RemovePackage com.microsoft.office.officehubrow "Microsoft 365"
call :RemovePackage com.linkedin.android "LinkedIn"
exit /b

:ChooseDevice
set "device="
echo.
echo  SELECT DEVICE
echo  --------------------------------------------------------------
adb devices
echo.
set /p "device=  Device ID (blank selects the first authorized device): "
if defined device goto CheckDevice
for /f "skip=1 tokens=1,2" %%A in ('adb devices') do (
    if "%%B"=="device" if not defined device set "device=%%A"
)
if not defined device (
    echo [ ERROR ] No authorized device. Enable USB debugging and accept the prompt.
    pause
    exit /b 1
)
:CheckDevice
adb -s "%device%" get-state 2>nul | findstr /x "device" >nul
if errorlevel 1 (
    echo [ ERROR ] Device "%device%" is not connected or authorized.
    pause
    exit /b 1
)
set "operationError="
set "stopPackages="
echo [ OK ] Using device: %device%
exit /b 0

:Confirm
echo.
echo  REVIEW BEFORE CONTINUING
echo  --------------------------------------------------------------
echo  %~1
echo  Package availability and behavior vary by device model.
set "confirm="
set /p "confirm=  Type YES to continue: "
if /i not "%confirm%"=="YES" exit /b 1
exit /b 0

:RemovePackage
if defined stopPackages exit /b 1
adb -s "%device%" get-state >nul 2>&1
if errorlevel 1 (
    echo [ ERROR ] Lost ADB connection while checking %~2. Stopping this pass.
    set "operationError=1"
    set "stopPackages=1"
    exit /b 1
)
set "packageList=%temp%\DebloatMyPhone-packages-%random%-%random%.tmp"
adb -s "%device%" shell pm list packages "%~1" > "%packageList%" 2>nul
if errorlevel 1 (
    del "%packageList%" >nul 2>&1
    echo [ ERROR ] ADB failed to check whether %~2 is installed. Stopping this pass.
    set "operationError=1"
    set "stopPackages=1"
    exit /b 1
)
findstr /x /c:"package:%~1" "%packageList%" >nul
if errorlevel 2 (
    del "%packageList%" >nul 2>&1
    echo [ ERROR ] Could not read the package list for %~2. Stopping this pass.
    set "operationError=1"
    set "stopPackages=1"
    exit /b 1
)
if errorlevel 1 (
    del "%packageList%" >nul 2>&1
    echo [ SKIP ] %~2 is not installed.
    exit /b 0
)
del "%packageList%" >nul 2>&1
if defined selectMode (
    choice /c YN /n /m "  Remove %~2 (%~1)? [Y/N] "
    if errorlevel 2 (
        echo [ KEEP ] %~2
        exit /b 0
    )
    if not errorlevel 1 (
        echo [ KEEP ] Selection cancelled; keeping %~2.
        exit /b 0
    )
)
echo [ REMOVE ] %~2 (%~1)...
adb -s "%device%" shell pm uninstall --user 0 "%~1"
if errorlevel 1 (
    echo [ ERROR ] Failed to remove %~1. Check the device connection and package state.
    set "operationError=1"
) else (
    echo [ OK ] Removed for user 0. Use Restore to reinstall it for this user.
)
exit /b 0

:RestorePackage
echo [ RESTORE ] %~1 for user 0...
adb -s "%device%" shell cmd package install-existing --user 0 "%~1"
if errorlevel 1 (
    echo [ ERROR ] Could not restore %~1. It may not exist in the system image.
    set "operationError=1"
) else (
    echo [ OK ] Restore command completed for %~1.
)
exit /b 0

:InstallFossPackage
if defined operationError exit /b 1
set "fossApk=%temp%\DebloatMyPhone-%~1.apk"
del "%fossApk%" >nul 2>&1
echo [ DOWNLOAD ] %~2 from the official F-Droid repository...
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $id='%~1'; $api=Invoke-RestMethod -Uri ('https://f-droid.org/api/v1/packages/'+$id); $version=[long]$api.suggestedVersionCode; if ($api.packageName -ne $id -or -not ($api.packages | Where-Object { [long]$_.versionCode -eq $version })) { throw 'F-Droid returned unexpected package metadata.' }; $apk=Join-Path $env:TEMP ('DebloatMyPhone-'+$id+'.apk'); Invoke-WebRequest -Uri ('https://f-droid.org/repo/'+$id+'_'+$version+'.apk') -OutFile $apk; if (-not (Test-Path -LiteralPath $apk) -or (Get-Item -LiteralPath $apk).Length -lt 100000) { throw 'Downloaded APK is missing or unexpectedly small.' }"
if errorlevel 1 (
    del "%fossApk%" >nul 2>&1
    echo [ ERROR ] Could not download the current %~2 APK from F-Droid.
    set "operationError=1"
    exit /b 1
)
echo [ INSTALL ] %~2 on device %device%...
adb -s "%device%" install -r "%fossApk%"
if errorlevel 1 (
    echo [ ERROR ] Could not install %~2. Check Android compatibility and device storage.
    set "operationError=1"
) else (
    echo [ OK ] %~2 installed.
)
del "%fossApk%" >nul 2>&1
exit /b 0

:OfferFossPackage
if defined operationError exit /b 1
echo [ OFFER ] %~2 - %~3
choice /c YN /n /m "  Install %~2? [Y/N] "
if errorlevel 2 (
    echo [ SKIP ] Keeping %~2 uninstalled.
    exit /b 0
)
if not errorlevel 1 (
    echo [ SKIP ] Selection cancelled; %~2 will not be installed.
    exit /b 0
)
call :InstallFossPackage %~1 "%~2"
exit /b 0

:Finished
echo.
if defined operationError (
    echo +--------------------------------------------------------------+
    echo ^|  FINISHED WITH ERRORS - review the messages above.            ^|
    echo +--------------------------------------------------------------+
) else (
echo +--------------------------------------------------------------+
echo ^|  OPERATION COMPLETE - review the status messages above.       ^|
echo +--------------------------------------------------------------+
)
pause
exit /b 0
