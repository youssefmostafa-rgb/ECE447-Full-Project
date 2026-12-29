@echo off
setlocal
pushd "%~dp0" || exit /b 1
wsl.exe -d Ubuntu -e bash ./scripts/demo.sh %*
set "rc=%errorlevel%"
popd
if not "%rc%"=="0" pause
exit /b %rc%
