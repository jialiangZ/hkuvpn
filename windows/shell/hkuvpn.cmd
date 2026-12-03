@echo off
setlocal
rem hkuvpn - HKU campus VPN, one command.
rem
rem   hkuvpn                 terminal mode (-t) + orphan guard: the tunnel
rem                          runs in a hidden elevated worker, the MFA code
rem                          is typed here, and closing this window after
rem                          "Connected" does not stop the VPN
rem   hkuvpn --status        layered health check
rem   hkuvpn --stop          stop the session (no UAC for a live worker)
rem   hkuvpn --logs          follow the OpenConnect log
rem   hkuvpn -f / -d / --mfa CODE / -t   passed through unchanged
rem
rem Any argument is forwarded to hkuvpn.ps1 verbatim, so the launcher stays
rem the single source of truth. This folder is separate from bin\ on purpose:
rem PowerShell runs a .ps1 script in preference to a .cmd with the same base
rem name, so hkuvpn.cmd must not sit next to hkuvpn.ps1 or the bare command
rem would mean something else in PowerShell than it does in cmd.
rem
rem Runs on the newest PowerShell on the machine. Order: HKUVPN_PS (an
rem explicit full path), pwsh.exe on PATH, the standard PowerShell 7 install
rem (%ProgramFiles%\PowerShell\7), the Store alias, then Windows PowerShell
rem 5.1 - which every Windows has. The launcher passes its own host down to
rem the workers it starts, so a PowerShell 7 machine stays on 7 end to end.
rem
rem Run install-path.ps1 once to put this folder on the user PATH.

set "PF=%ProgramW6432%"
if not defined PF set "PF=%ProgramFiles%"

set "HKUVPN_HOST="
if defined HKUVPN_PS if exist "%HKUVPN_PS%" set "HKUVPN_HOST=%HKUVPN_PS%"
if not defined HKUVPN_HOST for %%P in (pwsh.exe) do if not defined HKUVPN_HOST set "HKUVPN_HOST=%%~$PATH:P"
if not defined HKUVPN_HOST if exist "%PF%\PowerShell\7\pwsh.exe" set "HKUVPN_HOST=%PF%\PowerShell\7\pwsh.exe"
if not defined HKUVPN_HOST if exist "%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe" set "HKUVPN_HOST=%LOCALAPPDATA%\Microsoft\WindowsApps\pwsh.exe"
if not defined HKUVPN_HOST set "HKUVPN_HOST=powershell.exe"

if "%~1"=="" goto connect
"%HKUVPN_HOST%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\bin\hkuvpn.ps1" %*
exit /b %errorlevel%

:connect
"%HKUVPN_HOST%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0hkuvpn-connect.ps1"
exit /b %errorlevel%