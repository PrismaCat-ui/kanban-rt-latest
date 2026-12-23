@echo off
setlocal EnableExtensions
chcp 65001 >nul
cd /d "%~dp0"
if "%PORT%"=="" set "PORT=5000"
set "PYTHONUTF8=1"
set "PYTHONIOENCODING=utf-8"
set "PYCMD=python"
py -3 --version >nul 2>&1
if not errorlevel 1 set "PYCMD=py -3"
%PYCMD% --version >nul 2>&1
if errorlevel 1 goto nopython
set "TUN=serveo"
if /i "%~1"=="pinggy" set "TUN=pinggy"
where ssh.exe >nul 2>&1
if errorlevel 1 goto nossh
if exist "venv\Scripts\python.exe" (
"venv\Scripts\python.exe" -m pip --version >nul 2>&1
if errorlevel 1 (
echo [1/3] Removing broken virtual environment...
rmdir /s /q venv
)
)
if not exist "venv\Scripts\python.exe" (
echo [1/3] Creating virtual environment...
%PYCMD% -m venv venv
if errorlevel 1 goto fail
)
"venv\Scripts\python.exe" -m pip --version >nul 2>&1
if errorlevel 1 goto failpip
"venv\Scripts\python.exe" -c "import flask" >nul 2>&1
if errorlevel 1 (
echo [2/3] Installing dependencies...
"venv\Scripts\python.exe" -m pip install --disable-pip-version-check --retries 3 --timeout 30 -r requirements.txt
if errorlevel 1 goto fail
)
"venv\Scripts\python.exe" -c "import flask" >nul 2>&1
if errorlevel 1 goto fail
echo [3/3] Starting local server and public tunnel...
echo.
"venv\Scripts\python.exe" tunnel.py %TUN%
goto done
:nopython
echo Python 3 not found. Install it from https://www.python.org/downloads/ and enable "Add python.exe to PATH".
start "" "https://www.python.org/downloads/"
pause
exit /b 1
:nossh
echo OpenSSH client ssh.exe not found. Enable it in Windows Settings: Apps - Optional features - OpenSSH Client.
pause
exit /b 1
:failpip
echo.
echo pip is missing in venv. Close this window and run this file again; the broken venv will be recreated.
pause
exit /b 1
:fail
echo.
echo Failed. See errors above.
pause
exit /b 1
:done
echo.
echo Stopped.
pause
exit /b 0
