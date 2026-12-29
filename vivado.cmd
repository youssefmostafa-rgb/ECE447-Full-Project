@echo off
setlocal
pushd "%~dp0" || exit /b 1
set "caseid=%~1"
set "mode=%~2"
if not defined caseid set "caseid=D11"
if not defined mode set "mode=C"
if not exist "images\%caseid%.hex" goto usage
set "pol="
set "opts="
set "rtl=superscalar"
if /i "%mode%"=="S" set "pol=0"
if /i "%mode%"=="A" set "pol=1"
if /i "%mode%"=="B" set "pol=2"
if /i "%mode%"=="C" set "pol=3"
if not defined pol goto usage
if "%pol%"=="0" set "opts=-d SCALAR"
if "%pol%"=="0" set "rtl=scalar"
if /i "%caseid%"=="B01" set "opts=%opts% -d SHORT=1"
if /i "%caseid%"=="B02" set "opts=%opts% -d SHORT=1"
where xvlog >nul 2>&1 || goto missing
where xelab >nul 2>&1 || goto missing
where xsim >nul 2>&1 || goto missing
if not exist "build\xsim-%caseid%-%mode%" mkdir "build\xsim-%caseid%-%mode%"
copy /y "images\%caseid%.hex" "build\xsim-%caseid%-%mode%\case.hex" >nul || goto fail
cd /d "build\xsim-%caseid%-%mode%" || goto fail
call xvlog -sv -i ../../rtl -i ../../tb -d POLICY=%pol% %opts% ../../rtl/%rtl%.v ../../tb/core_tb.sv
if errorlevel 1 goto fail
call xelab -debug typical work.core_tb -s ece447_core
if errorlevel 1 goto fail
if /i "%~3"=="batch" goto batch
echo Select Run All. Zoom past initialization to 8180 ns. Check for PASS.
call xsim ece447_core -gui
if errorlevel 1 goto fail
goto success
:batch
call xsim ece447_core -runall -log simulation.log
if errorlevel 1 goto fail
findstr /b /c:"PASS " simulation.log >nul || goto fail
:success
popd
exit /b 0
:usage
echo Usage: vivado.cmd [D11 or B01 etc.] [S A B C] [batch]
goto fail
:missing
echo Open a Vivado configured command prompt first. See VIVADO.md.
:fail
echo Unable to complete simulation. Keep the console text and build logs.
popd
exit /b 1
