@echo off
setlocal
pushd "%~dp0" || exit /b 1
wsl.exe -d Ubuntu -e bash ./run.sh %*
set "rc=%errorlevel%"
popd
if "%~1"=="" pause
exit /b %rc%
