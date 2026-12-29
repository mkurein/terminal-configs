@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "ROOT=C:\Xilinx\14.7\ISE_DS"
set "APP=%LOCALAPPDATA%\ISE147\Win11"
set "PATCH=%APP%\nt64"
set "SOURCE=%~f0"
set "LOG=%~dp0ISE147-result.log"
set "ZIP=%USERPROFILE%\Downloads\xilinx-ise-win10-hang-hotfix.zip"
if exist "%~dp0xilinx-ise-win10-hang-hotfix.zip" set "ZIP=%~dp0xilinx-ise-win10-hang-hotfix.zip"
if not exist "%ROOT%\settings64.bat" goto failed
if /i "%~1"=="ise" goto env
if /i "%~1"=="pa" goto env
echo Setup %DATE% %TIME% >"%LOG%"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';if((Get-FileHash -LiteralPath $env:ZIP).Hash -ne '9CF48F4E08E54194CB01F6751FADF59C442F3E2B88BB93891B50087258C54703'){throw 'Wrong NI archive'}; Expand-Archive -LiteralPath $env:ZIP -DestinationPath $env:APP -Force; 'NI archive OK'" >>"%LOG%" 2>&1
if errorlevel 1 goto failed
if not exist "%APP%\Xilinx.lic" if exist "%~dp0Xilinx.lic" copy /-y "%~dp0Xilinx.lic" "%APP%\Xilinx.lic" >nul
:env
call "%ROOT%\settings64.bat"
set "XILINX_VC_CHECK_NOOP=1"
set "XIL_PA_NO_REDIST_CHECK=1"
if not defined XILINXD_LICENSE_FILE if exist "%APP%\Xilinx.lic" set "XILINXD_LICENSE_FILE=%APP%\Xilinx.lic"
set "PATH=%PATCH%;%PATH%"
set "RDI_PREPEND_PATH=%PATCH%"
cd /d "%PATCH%" || goto failed
powershell.exe -NoProfile -Command "if((Get-FileHash -LiteralPath '.\libPortability.dll').Hash -ne 'F31D61BAE911A382DF552EE477B07F52729FC65B414F85617188591147BFA1E6'){exit 1}" || goto failed
powershell.exe -NoProfile -Command "if((Get-FileHash -LiteralPath ($env:APP+'\nt\libPortability.dll')).Hash -ne '6B36659BDF3207271B33057E6C6E61E3B3D734AFFD6A7CFC80672B8B3A73B07B'){exit 1}" || goto failed
if /i "%~1"=="ise" goto ise
if /i "%~1"=="pa" goto pa
set "D=%APP%\test-%RANDOM%-%RANDOM%"
mkdir "%D%" || goto failed
cd /d "%D%" || goto failed
echo %D% >>"%LOG%"
copy "%PATCH%\libPortability.dll" . >nul
echo module blink^(input clk, output reg led^); always @^(posedge clk^) led ^<= ~led; endmodule>blink.v
echo verilog work "blink.v">blink.prj
echo run -ifn blink.prj -ifmt mixed -top blink -ofn blink.ngc -ofmt NGC -p xc6slx9-2-tqg144>blink.xst
echo Testing XST on Spartan-6 LX9...
call :run xst "-ifn blink.xst -ofn blink.syr" blink.ngc
if errorlevel 1 goto status
echo Synthesis OK >>"%LOG%"
copy /y "%SOURCE%" "%APP%\ISE147-Win11.cmd" >nul || goto failed
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';$s=New-Object -ComObject WScript.Shell;foreach($a in 'ise','pa'){$name=if($a -eq 'ise'){'ISE 14.7 Win11'}else{'PlanAhead 14.7 Win11'};$path=Join-Path ([Environment]::GetFolderPath('Desktop')) ($name+'.lnk');$l=$s.CreateShortcut($path);if((Test-Path $path) -and $l.TargetPath -ne ($env:APP+'\ISE147-Win11.cmd')){throw 'Shortcut exists'};$l.TargetPath=$env:APP+'\ISE147-Win11.cmd';$l.Arguments=$a;$l.WorkingDirectory=$env:PATCH;$l.WindowStyle=7;$l.IconLocation=if($a -eq 'ise'){$env:ROOT+'\ISE\bin\nt64\ise.exe,0'}else{$env:ROOT+'\PlanAhead\bin\unwrapped\win64.o\planAhead.exe,0'};$l.Save();$name+' saved'}" >>"%LOG%" 2>&1
call :ise
call :pa
cd /d "%D%"
call :run ngdbuild "-p xc6slx9-tqg144-2 blink.ngc blink.ngd" blink.ngd
if errorlevel 1 goto status
call :run map "-p xc6slx9-tqg144-2 -o mapped.ncd blink.ngd blink.pcf" mapped.ncd
if errorlevel 1 goto status
call :run par "-w mapped.ncd routed.ncd blink.pcf" routed.ncd
if errorlevel 1 goto status
call :run bitgen "-w routed.ncd blink.bit blink.pcf" blink.bit
if errorlevel 1 goto status
echo BITSTREAM OK >>"%LOG%"
:status
powershell.exe -NoProfile -Command "Get-Process ise,_pn,planAhead,xst,javaw,xlcm -ErrorAction SilentlyContinue | Where-Object {$_.Path -like 'C:\Xilinx\*'} | ForEach-Object { $_.Id.ToString()+' '+$_.Path+' '+$_.MainWindowTitle+' CPU '+$_.CPU; $_.Modules | Where-Object ModuleName -match 'libPortability|msvcr90' | ForEach-Object FileName }" >>"%LOG%" 2>&1
if not exist blink.bit echo BUILD INCOMPLETE >>"%LOG%"
echo DONE >>"%LOG%"
type "%LOG%"
pause
exit /b
:ise
cd /d "%PATCH%"
start "ISE" "%ROOT%\ISE\bin\nt64\ise.exe"
exit /b
:pa
cd /d "%APP%\nt" || goto failed
set "RDI_PREPEND_PATH=%APP%\nt"
set "PATH=%APP%\nt;%PATH%"
start "PlanAhead" /min "%ComSpec%" /d /c call "%ROOT%\PlanAhead\bin\planAhead.bat" -m32
exit /b
:run
echo %1 ...
set "TOOL=%~1"
set "ARGS147=%~2"
echo %1 >>"%LOG%"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop';$t=$env:TOOL;$p=Start-Process ($env:ROOT+'\ISE\bin\nt64\unwrapped\'+$t+'.exe') -ArgumentList $env:ARGS147 -WorkingDirectory $env:D -WindowStyle Hidden -RedirectStandardOutput ($t+'.out') -RedirectStandardError ($t+'.err') -PassThru;$handle=$p.Handle;if(!$p.WaitForExit(120000)){'TIMEOUT';$p.Kill();exit 1};$p.WaitForExit();'exit '+$p.ExitCode;Get-Content ($t+'.err') -Tail 8;Get-Content ($t+'.out') -Tail 8;exit $p.ExitCode" >>"%LOG%" 2>&1
if not "%ERRORLEVEL%"=="0" exit /b 1
if not exist "%~3" exit /b 1
for %%F in ("%~3") do if %%~zF EQU 0 exit /b 1
exit /b 0
:failed
echo Setup or test failed. See ISE147-result.log
if exist "%LOG%" type "%LOG%"
pause
exit /b 1
