@echo off
setlocal
set "INPDF_SETUP_DIR=%~dp0"
set "INPDF_SETUP_ACTION=Install"
set "INPDF_PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if exist "%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe" set "INPDF_PS=%SystemRoot%\Sysnative\WindowsPowerShell\v1.0\powershell.exe"
"%INPDF_PS%" -NoProfile -ExecutionPolicy Bypass -Command "$script=Join-Path $env:INPDF_SETUP_DIR 'Setup.ps1'; $id=[Security.Principal.WindowsIdentity]::GetCurrent(); $p=New-Object Security.Principal.WindowsPrincipal($id); if ($p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { & $script -Action $env:INPDF_SETUP_ACTION; exit $LASTEXITCODE }; try { $launchArgs='-NoProfile -ExecutionPolicy Bypass -File '+[char]34+$script+[char]34+' -Action '+$env:INPDF_SETUP_ACTION+' -PauseAtEnd'; $proc=Start-Process -FilePath (Join-Path $PSHOME 'powershell.exe') -ArgumentList $launchArgs -Verb RunAs -Wait -PassThru; exit $proc.ExitCode } catch { Write-Host ('Khong khoi dong duoc bo cai: '+$_.Exception.Message); exit 1 }"
set "INPDF_RESULT=%ERRORLEVEL%"
echo.
if not "%INPDF_RESULT%"=="0" echo Thao tac chua hoan tat. Xem thong bao loi o tren.
pause
exit /b %INPDF_RESULT%
