@ECHO OFF

TITLE MCW INITIAL SETUP

setlocal enabledelayedexpansion

:CHECK_OS
FOR /f "tokens=2,3 delims=[.]" %%a IN ('ver') DO SET WVer=%%a.%%b
SET WVer=%WVer:Version =%
ECHO %WVer%

::Check Windows Version
IF EXIST "%PROGRAMFILES(X86)%" (SET _bit=X64) ELSE (SET _bit=X86)
IF %WVer%==5.1 goto CHECKXP
IF %WVer%==6.0 goto ELEVATE
IF %WVer%==6.1 goto ELEVATE
IF %WVer%==6.2 goto ELEVATE
IF %WVer%==6.3 goto ELEVATE
IF %WVer%==10.0 goto ELEVATE
goto warn_and_exit

:warn_and_exit
echo Machine OS cannot be determined.
pause
exit

:ELEVATE
:: Check for Mandatory Label\High Mandatory Level
whoami /groups | find "S-1-16-12288" > nul
if "%errorlevel%"=="0" (
echo Running as elevated user. Continuing script.
) else (
CLS
COLOR 0C
echo Not running as elevated user.
ECHO.
echo Close and Right Click Run As Administrator
ECHO.
ECHO.
pause
exit
)

for %%i in ("%~dp0.") do SET "currPath=%%~fi"

echo currPath: "%currPath%"
echo.

echo Running Vista_7_Necessities.exe
start cmd /C "%currPath%\Vista_7_Necessities.exe"
pause

echo.
echo Running ClearDiskInfo.exe
start cmd /C "%currPath%\ClearDiskInfo.exe"
pause

echo.
echo Check TM:
echo Record CPU, Mem, and Dsk usage
echo Check start up items
TaskMgr
pause

echo.
echo Check notification area
echo Record any antivirus or vpn that may be running
echo Record if there are a lot of items running and if any are suspicious
pause

echo.
echo Check add/remove list:
echo Look for security apps, cleaners, driver updaters, or other junk apps
pause

echo.
echo Check event viewer for critical logs (HDD\BSOD\NTFS)
pause

echo.
echo Disable Real Time Protection in Windows Defender
start ms-settings:windowsdefender
pause

REM Close Microsoft Edge
tasklist /FI "IMAGENAME eq msedge.exe" 2>NUL | find /I /N "msedge.exe">NUL
if "%ERRORLEVEL%"=="0" (
    taskkill /F /IM msedge.exe /T
)

REM Close Chrome
tasklist /FI "IMAGENAME eq chrome.exe" 2>NUL | find /I /N "chrome.exe">NUL
if "%ERRORLEVEL%"=="0" (
    taskkill /F /IM chrome.exe /T
)

REM Close Firefox
tasklist /FI "IMAGENAME eq firefox.exe" 2>NUL | find /I /N "firefox.exe">NUL
if "%ERRORLEVEL%"=="0" (
    taskkill /F /IM firefox.exe /T
)

REM Close DuckDuckGo
tasklist /FI "IMAGENAME eq DuckDuckGo.exe" 2>NUL | find /I /N "DuckDuckGo.exe">NUL
if "%ERRORLEVEL%"=="0" (
    taskkill /F /IM DuckDuckGo.exe /T
)

REM Close Brave
tasklist /FI "IMAGENAME eq brave.exe" 2>NUL | find /I /N "brave.exe">NUL
if "%ERRORLEVEL%"=="0" (
    taskkill /F /IM brave.exe /T
)

REM Close AOLDesktop
tasklist /FI "IMAGENAME eq AolDesktop.exe" 2>NUL | find /I /N "AolDesktop.exe">NUL
if "%ERRORLEVEL%"=="0" (
    taskkill /F /IM AolDesktop.exe /T
)

REM Close NortonBrowser
tasklist /FI "IMAGENAME eq NortonBrowser.exe" 2>NUL | find /I /N "NortonBrowser.exe">NUL
if "%ERRORLEVEL%"=="0" (
    taskkill /F /IM NortonBrowser.exe /T
)

echo.
echo Running BB-REGULAR-CLEAN.bat
start cmd /C "C:\MCW_Tools\BB-REGULAR-CLEAN.bat"
pause

echo.
echo Running ATF-Cleaner3.0.0.2.exe
start cmd /C "%currPath%\ATF-Cleaner3.0.0.2.exe"
pause

echo.
echo Running 1-AdwCleaner.exe
mkdir "C:\AdwCleaner\TempLogs" 2>nul
if EXIST "C:\AdwCleaner\Logs\*" del /Q "C:\AdwCleaner\Logs\*"
start cmd /C "%currPath%\1-AdwCleaner.exe"
pause

timeout /t 5 >nul
if EXIST "C:\AdwCleaner\Logs\AdwCleaner[C00].txt" (
    copy /Y "C:\AdwCleaner\Logs\AdwCleaner[C00].txt" "C:\MCW_Tools\LOGS\AdwCleaner[C00].txt"
) else if EXIST "C:\AdwCleaner\Logs\AdwCleaner[S00].txt" (
    copy /Y "C:\AdwCleaner\Logs\AdwCleaner[S00].txt" "C:\MCW_Tools\LOGS\AdwCleaner[C00].txt"
)

echo.
echo Running MBAM4.bat
start cmd /C "%currPath%\MBAM4.bat"

echo.
echo Add the following exceptions to MBAM:
echo.
echo Folders
echo C:\MCW_Tools
echo C:\Program Files\Windows Defender
echo C:\Program Files (x86)\Windows Defender
echo C:\ProgramData\Microsoft\Windows Defender
echo.
echo Files
echo C:\MCW_Tools\tdsskiller.exe
echo C:\Windows\servicing\TrustedInstaller.exe
echo C:\Program Files\Windows Defender\MsMpEng.exe
echo C:\Program Files\Windows Defender\MpCmdRun.exe
echo C:\Program Files\Windows Defender\NisSrv.exe
pause

echo.
echo Running EMERGENCY-INSTALL-DL.bat
start cmd /C "%currPath%\EMERGENCY-INSTALL-DL.bat"
pause

echo.
echo Running RUN_THIS.bat
start cmd /C "C:\MCWinstallation\RUN_THIS.bat"
pause

echo.
echo Running spywareblastersetup60.exe
start cmd /C "%currPath%\spywareblastersetup60.exe"
pause

echo.
echo Running Barndoors
start cmd /C "C:\MCW_Tools\BARN_DOORS_VERSION_CHECK.bat"
pause

echo.
echo Reenable Real Time Protection in Windows Defender
pause

echo.
echo Running scheduler.exe
start cmd /C "C:\MCW_Tools\scheduler.exe"
pause

echo.
echo Running Purge+Create-SysRestore.vbs
start cmd /C "C:\Users\Public\Desktop\Purge+Create-SysRestore.vbs"
pause

echo.
echo Check for priority WU and install
pause

REM Clean up remaining files
IF EXIST "%currPath%\EMERGENCY-INSTALL-DL.bat" (del "%currPath%\EMERGENCY-INSTALL-DL.bat")
IF EXIST "%currPath%\spywareblastersetup60.exe" (del "%currPath%\spywareblastersetup60.exe")
IF EXIST "%currPath%\MBAM4.bat" (del "%currPath%\MBAM4.bat")
IF EXIST "%currPath%\rkill.txt" (del "%currPath%\rkill.txt")
IF EXIST "%currPath%\Vista_7_Necessities.exe" (del "%currPath%\Vista_7_Necessities.exe")
IF EXIST "%currPath%\backupcalc.exe" (del "%currPath%\backupcalc.exe")
IF EXIST "%currPath%\IDriveWinSetup.exe" (del "%currPath%\IDriveWinSetup.exe")
del "C:\Users\Public\Desktop\MCW\Education by My Computer Works.url"
move /Y "%currPath%\CrystalDiskInfo9_4_4" "C:\MCW_Tools\CrystalDiskInfo9_4_4"
move /Y "%currPath%\ClearDiskInfo.exe" "C:\MCW_Tools\ClearDiskInfo.exe"
move /Y "%currPath%\1-AdwCleaner.exe" "C:\MCW_Tools\1-AdwCleaner.exe"
move /Y "%currPath%\ATF-Cleaner3.0.0.2.exe" "C:\MCW_Tools\ATF-Cleaner3.0.0.2.exe"
move /Y "C:\Users\Public\Desktop\Malwarebytes.lnk" "C:\Users\Public\Desktop\MCW\Malwarebytes.lnk"
move /Y "C:\Users\Public\Desktop\Firefox.lnk" "C:\Users\Public\Desktop\MCW\Firefox.lnk"
move /Y "C:\Users\Public\Desktop\SpywareBlaster.lnk" "C:\Users\Public\Desktop\MCW\SpywareBlaster.lnk"
move /Y "C:\Users\Public\Desktop\PC_Issues.pdf" "C:\Users\Public\Desktop\MCW\PC_Issues.pdf"
move /Y "C:\Users\Public\Desktop\Data Protection offer.pdf" "C:\Users\Public\Desktop\MCW\Data Protection offer.pdf"
echo.

pause

goto 2>nul & del "%~f0"
