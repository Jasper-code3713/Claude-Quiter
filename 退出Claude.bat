@echo off
setlocal
:: self-elevate to admin if needed
net session >nul 2>&1
if not "%errorlevel%"=="0" (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo Closing Claude...

:: stop Claude Cowork background service (runs as SYSTEM, needs admin)
sc stop CoworkVMService >nul 2>&1
timeout /t 1 /nobreak >nul

:: graceful close first, then force kill main process and package helpers
taskkill /IM claude.exe >nul 2>&1
timeout /t 1 /nobreak >nul
for %%n in (claude.exe claude-ssh-askpass.exe claude-ssh-proxy.exe claude-ssh-broker.exe claude-make-data-folder.exe cowork-svc.exe chrome-native-host.exe) do (
    taskkill /F /T /IM %%n >nul 2>&1
)

:: kill anything whose process name contains claude or whose path is under WindowsApps\Claude_*
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match 'claude|cowork' -or ($_.Path -and $_.Path -like '*WindowsApps\Claude_*') } | ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue }"

timeout /t 1 /nobreak >nul
echo Remaining:
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match 'claude|cowork' -or ($_.Path -and $_.Path -like '*WindowsApps\Claude_*') }; if ($p) { $p | Select-Object Id,ProcessName,Path | Format-Table -AutoSize } else { 'All Claude processes closed.' }"
echo.
sc query CoworkVMService | findstr /I "STATE"
echo.
pause
