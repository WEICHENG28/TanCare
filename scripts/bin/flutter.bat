@echo off
rem TanCare shim: keep Flutter/Dart/Gradle user-level state inside D:\TanCare_app (see docs/decisions/0002).
rem APPDATA/LOCALAPPDATA are overridden only for this process tree; gh and git keep the real values.
setlocal
for %%I in ("%~dp0..\..\..") do set "TANCARE_ROOT=%%~fI"
set "APPDATA=%TANCARE_ROOT%\cache\appdata\Roaming"
set "LOCALAPPDATA=%TANCARE_ROOT%\cache\appdata\Local"
if not exist "%APPDATA%" mkdir "%APPDATA%"
if not exist "%LOCALAPPDATA%" mkdir "%LOCALAPPDATA%"
call "%TANCARE_ROOT%\tools\flutter\bin\flutter.bat" %*
exit /b %ERRORLEVEL%
