@echo off
title Browser Lock Diagnose
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator permission...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo ==========================================
echo   Browser Lock - Diagnose
echo ==========================================
echo.
echo [1] Script file exists?
if exist "C:\BrowserLock\BrowserLock.ps1" (echo     OK) else (echo     PROBLEM: C:\BrowserLock\BrowserLock.ps1 is MISSING)
echo.
echo [2] Password hash written into script?
findstr /c:"__HASH__" "C:\BrowserLock\BrowserLock.ps1" >nul 2>&1 && (echo     PROBLEM: hash placeholder not replaced) || (echo     OK)
echo.
echo [3] Scheduled task info:
schtasks /query /tn "BrowserLock" /v /fo list 2>nul | findstr /i /r /c:"^Status" /c:"Last Run Result" /c:"Run As User" /c:"Task To Run"
echo.
echo [4] Is the lock script running in the background right now?
powershell -NoProfile -Command "$p=Get-CimInstance Win32_Process -Filter \"Name='powershell.exe'\" | Where-Object { $_.CommandLine -like '*BrowserLock.ps1*' }; if($p){'     YES, running (PID '+($p.ProcessId -join ',')+')'}else{'     NO, not running'}"
echo.
echo [5] Firefox processes (open Firefox first if you want to see them):
powershell -NoProfile -Command "$f=Get-Process firefox -ErrorAction SilentlyContinue; if($f){$f | Select-Object Id, MainWindowHandle | Format-Table -AutoSize | Out-String}else{'     Firefox is not running'}"
echo.
echo [6] Stopping any hidden copy and running the lock VISIBLY.
echo     Leave this window open, then open Firefox.
echo     If a password box appears, the script works.
echo     If you see red errors, copy them and send them to me.
echo     Press Ctrl+C to stop.
echo.
powershell -NoProfile -Command "Get-CimInstance Win32_Process -Filter \"Name='powershell.exe'\" | Where-Object { $_.CommandLine -like '*BrowserLock.ps1*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }"
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\BrowserLock\BrowserLock.ps1"
echo.
pause
